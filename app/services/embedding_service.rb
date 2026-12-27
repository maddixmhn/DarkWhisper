# Turns text into a vector with the account's embedding model, or the installation's OpenAI key.
# Returns nil when neither works; the knowledge base then searches by words.
class EmbeddingService
  MODEL = 'text-embedding-3-small'.freeze
  DIMENSIONS = 1536

  pattr_initialize [:text!, :account!]

  def generate
    config = WhiskerAi::ProviderResolver.new(account: account).embedding || system_config
    return if config.nil? || text.blank?

    response = HTTParty.post("#{config[:api_base]}/embeddings",
                             headers: { 'Authorization' => "Bearer #{config[:api_key]}", 'Content-Type' => 'application/json' },
                             body: { model: config[:model], input: text.truncate(8000) }.to_json, timeout: 10)
    vector = response.parsed_response.dig('data', 0, 'embedding') if response.success?
    vector if vector&.length == DIMENSIONS
  rescue StandardError => e
    Rails.logger.error("[EmbeddingService] #{e.class}: #{e.message}")
    nil
  end

  private

  def system_config
    key = InstallationConfig.find_by(name: 'CAPTAIN_OPEN_AI_API_KEY')&.value
    return if key.blank?

    endpoint = InstallationConfig.find_by(name: 'CAPTAIN_OPEN_AI_ENDPOINT')&.value.presence || 'https://api.openai.com'
    { api_key: key, api_base: "#{endpoint.chomp('/')}/v1", model: MODEL }
  end
end
