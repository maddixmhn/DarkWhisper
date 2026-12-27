require 'rails_helper'

RSpec.describe 'Own AI provider and knowledge base' do
  let(:account) { create(:account) }
  let(:inbox) { create(:inbox, account: account, ai_auto_reply: true) }
  let(:conversation) { create(:conversation, account: account, inbox: inbox, assignee: nil) }
  let(:message) { create(:message, account: account, inbox: inbox, conversation: conversation, message_type: :incoming, content: 'What is the delivery time?') }
  let(:answer) { { id: '1', object: 'chat.completion', model: 'llama3', choices: [{ index: 0, message: { role: 'assistant', content: 'Two days.' }, finish_reason: 'stop' }] } }
  let!(:chat) do
    stub_request(:post, 'http://ollama.test/v1/chat/completions').to_return(status: 200, body: answer.to_json, headers: { 'Content-Type' => 'application/json' })
  end

  def provider(**attrs)
    account.whisker_ai_providers.create!({ name: 'Own', base_url: 'http://ollama.test/', models: ['llama3'], api_key: 'secret' }.merge(attrs))
  end

  it 'answers from the knowledge base with a model that no public list knows' do
    provider
    account.knowledge_bases.create!(name: 'Delivery', content: 'Delivery takes two days.')

    expect { AiAutoReplyService.new(message: message).perform }.to change { conversation.messages.outgoing.count }.by(1)
    expect(conversation.messages.outgoing.last.content).to eq('Two days.')
    expect(chat.with { |request| request.body.include?('llama3') && request.body.include?('Delivery takes two days.') }).to have_been_requested
  end

  it 'stays silent when a colleague is online, assigned, has answered, or AI replies are off' do
    provider
    reply = -> { AiAutoReplyService.new(message: Message.find(message.id)).perform }
    agent = create(:user, account: account)
    create(:inbox_member, inbox: inbox, user: agent)

    allow(OnlineStatusTracker).to receive(:get_available_users).and_return({ agent.id.to_s => 'online' })
    reply.call
    allow(OnlineStatusTracker).to receive(:get_available_users).and_return({})
    inbox.update!(ai_auto_reply: false)
    reply.call
    inbox.update!(ai_auto_reply: true)
    create(:message, account: account, inbox: inbox, conversation: conversation, message_type: :outgoing)
    reply.call

    expect(chat).not_to have_been_requested
  end

  it 'prefers the primary provider, separates embedding models and accepts addresses with or without /v1' do
    provider(name: 'First')
    provider(name: 'Main', base_url: 'http://main.test/v1', models: %w[bge-m3 qwen3], is_primary: true)
    resolver = WhiskerAi::ProviderResolver.new(account: account)

    expect(resolver.chat).to include(api_base: 'http://main.test/v1', model: 'qwen3')
    expect(resolver.embedding).to include(model: 'bge-m3')
  end

  it 'finds knowledge by words, only of the same account and only when enabled' do
    wanted = account.knowledge_bases.create!(name: 'Returns', content: 'You can return goods within 14 days.')
    account.knowledge_bases.create!(name: 'Old returns', content: 'return return', enabled: false)
    create(:account).knowledge_bases.create!(name: 'Other', content: 'return goods')

    expect(RagRetrievalService.new(query: 'How do I return it?', account: account).retrieve).to eq([wanted])
    expect(RagRetrievalService.new(query: '100% _', account: account).retrieve).to eq([])
  end

  it 'finds knowledge by meaning when an embedding model is there' do
    provider(models: %w[llama3 text-embedding-3-small])
    vector = Array.new(1536, 0.0).tap { |v| v[0] = 1.0 }
    stub_request(:post, 'http://ollama.test/v1/embeddings')
      .to_return(status: 200, body: { data: [{ embedding: vector }] }.to_json, headers: { 'Content-Type' => 'application/json' })
    entry = account.knowledge_bases.create!(name: 'Opening hours', content: 'Nine to five.')

    expect(RagRetrievalService.new(query: 'When are you there?', account: account).retrieve).to eq([entry])
  end
end
