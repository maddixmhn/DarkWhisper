require 'rails_helper'

RSpec.describe FlowExecutionService do
  let(:conversation) { create(:conversation, status: :open) }
  let(:message) { create(:message, conversation: conversation, account: conversation.account, message_type: :incoming, content: 'I want a REFUND') }
  let(:nodes) do
    [{ id: 't', type: 'trigger', data: { event: 'message_created' } },
     { id: 'c', type: 'condition', data: { field: 'message_content', operator: 'contains', value: 'refund' } },
     { id: 'yes', type: 'action', data: { action: 'add_label', label: 'refund' } },
     { id: 'no', type: 'send_message', data: { content: 'Hello' } }]
  end
  let(:edges) do
    [{ source: 't', target: 'c' }, { source: 'c', target: 'yes', label: 'true' }, { source: 'c', target: 'no', label: 'false' }]
  end
  let(:flow) { conversation.account.conversation_flows.create!(name: 'F', enabled: true, flow_data: { nodes: nodes, edges: edges }) }

  def run(with = message)
    described_class.new(flow: flow, conversation: conversation, message: with).perform
  end

  it 'takes the branch that fits' do
    run
    expect(conversation.reload.label_list).to eq(['refund'])
    expect(conversation.messages.outgoing.count).to eq(0)

    message.update!(content: 'Good morning')
    expect { run }.to change { conversation.messages.outgoing.count }.by(1)
    expect(flow.reload.execution_count).to eq(2)
  end

  it 'ends a circle and ignores fields and agents it does not know' do
    nodes[1][:data] = { field: 'destroy', operator: 'equals', value: '' }
    nodes[2][:data] = { action: 'assign_agent', agent_id: create(:user).id }
    edges << { source: 'yes', target: 'c' }
    run
    expect(conversation.reload.assignee).to be_nil
  end

  it 'starts for its own trigger, and never from its own changes' do
    flow
    listener = ConversationFlowListener.instance
    event = ->(by) { Events::Base.new('message.created', Time.zone.now, message: message, performed_by: by) }

    expect { listener.message_created(event.call(nil)) }.to have_enqueued_job(ConversationFlowJob).once
    expect { listener.message_created(event.call(flow)) }.not_to have_enqueued_job(ConversationFlowJob)
  end
end
