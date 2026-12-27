require 'rails_helper'

RSpec.describe 'AI, knowledge and flow settings', type: :request do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account: account, role: :administrator) }
  let(:agent) { create(:user, account: account, role: :agent) }
  let(:base) { "/api/v1/accounts/#{account.id}" }
  let(:provider) { { name: 'Own', base_url: 'http://ollama.test', models: ['llama3'], api_key: 'top-secret' } }

  it 'keeps agents out of every page' do
    %w[whisker_ai/providers knowledge_bases conversation_flows client_error_reports].each do |path|
      get "#{base}/#{path}", headers: agent.create_new_auth_token, as: :json
      expect(response).to have_http_status(:unauthorized), path
    end
  end

  it 'stores the key, never shows it, and keeps it when the field stays empty' do
    post "#{base}/whisker_ai/providers", params: { provider: provider }, headers: admin.create_new_auth_token, as: :json
    expect(response).to have_http_status(:ok)
    expect(response.body).not_to include('top-secret')
    id = response.parsed_body['id']

    patch "#{base}/whisker_ai/providers/#{id}", params: { provider: { name: 'New', api_key: '' } }, headers: admin.create_new_auth_token, as: :json
    expect(account.whisker_ai_providers.find(id)).to have_attributes(name: 'New', api_key: 'top-secret')

    get "#{base}/whisker_ai/providers", headers: admin.create_new_auth_token, as: :json
    expect(response.parsed_body.first).to include('name' => 'New', 'has_api_key' => true)
    expect(response.body).not_to include('top-secret')
  end

  it 'moves the primary mark from one provider to the other' do
    first = account.whisker_ai_providers.create!(provider.merge(is_primary: true))
    second = account.whisker_ai_providers.create!(provider)
    post "#{base}/whisker_ai/providers/#{second.id}/set_primary", headers: admin.create_new_auth_token, as: :json
    expect([first.reload.is_primary, second.reload.is_primary]).to eq([false, true])
  end

  it 'takes widget errors only for a real website and cuts them to size' do
    widget = create(:channel_widget, account: account)
    report = { platform: 'widget', message: 'x' * 5000 }
    post '/api/v1/client_errors', params: { client_error_report: report.merge(website_token: 'made-up') }
    expect(response).to have_http_status(:not_found)
    post '/api/v1/client_errors', params: { client_error_report: report.merge(website_token: widget.website_token) }
    expect(response).to have_http_status(:ok)
    expect(account.client_error_reports.last.message.length).to eq(1000)
  end
end
