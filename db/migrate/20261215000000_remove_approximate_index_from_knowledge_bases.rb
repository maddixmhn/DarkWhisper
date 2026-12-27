# An ivfflat index built on an empty table misses rows. A few thousand entries per account are fast without it.
class RemoveApproximateIndexFromKnowledgeBases < ActiveRecord::Migration[7.1]
  def up
    remove_index :knowledge_bases, :embedding, if_exists: true
  end

  def down; end
end
