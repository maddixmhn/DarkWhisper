# Picks the account's own AI provider. Returns nil when it has none that fits; callers then use the installation's key.
class WhiskerAi::ProviderResolver
  EMBEDDING_NAME = /embed|bge|e5-/i

  pattr_initialize [:account!]

  def chat
    find { |model| !model.match?(EMBEDDING_NAME) }
  end

  def embedding
    find { |model| model.match?(EMBEDDING_NAME) }
  end

  private

  def find(&)
    account.whisker_ai_providers.enabled.by_priority.each do |provider|
      model = provider.models.find(&)
      return { api_key: provider.api_key.presence || 'none', api_base: provider.api_base, model: model } if model
    end
    nil
  end
end
