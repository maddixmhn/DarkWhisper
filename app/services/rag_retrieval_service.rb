# Finds the knowledge base entries that fit a question: by meaning when embeddings work, by words otherwise.
class RagRetrievalService
  MAX_DISTANCE = 0.65

  pattr_initialize [:query!, :account!, { limit: 5 }]

  def retrieve
    return [] if query.blank?

    by_meaning.presence || KnowledgeBase.search_words(query, account: account, limit: limit)
  end

  def retrieve_as_context
    entries = retrieve
    return '' if entries.blank?

    "Knowledge:\n#{entries.map { |entry| "## #{entry.name}\n#{entry.content.truncate(4000)}" }.join("\n\n")}"
  end

  private

  def by_meaning
    vector = EmbeddingService.new(text: query, account: account).generate
    return [] unless vector

    KnowledgeBase.search(vector, account: account, limit: limit).select { |entry| entry.neighbor_distance <= MAX_DISTANCE }
  end
end
