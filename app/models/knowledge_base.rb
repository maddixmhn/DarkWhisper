# [whisker] Knowledge the AI may answer from
class KnowledgeBase < ApplicationRecord
  belongs_to :account
  has_neighbors :embedding, normalize: true

  scope :enabled, -> { where(enabled: true) }

  validates :name, :content, presence: true

  before_save :generate_embedding, if: :content_changed?

  def self.search(vector, account:, limit: 5)
    enabled.where(account: account).nearest_neighbors(:embedding, vector, distance: 'cosine').limit(limit)
  end

  def self.search_words(query, account:, limit: 5)
    words = query.downcase.scan(/[[:alnum:]]{3,}/).uniq.first(12)
    return [] if words.empty?

    patterns = words.map { |word| "%#{sanitize_sql_like(word)}%" }
    found = enabled.where(account: account).where('name ILIKE ANY (ARRAY[:p]) OR content ILIKE ANY (ARRAY[:p])', p: patterns).limit(200)
    found.max_by(limit) { |entry| words.count { |word| "#{entry.name} #{entry.content}".downcase.include?(word) } }
  end

  def as_json(options = {})
    super({ except: [:embedding] }.merge(options || {}))
  end

  private

  def generate_embedding
    self.embedding = EmbeddingService.new(text: content, account: account).generate
  end
end
