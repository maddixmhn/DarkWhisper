# [whisker] A flow drawn in the flow editor: { nodes: [{ id, type, data }], edges: [{ source, target, label }] }.
# The two edges that leave a condition are labelled "true" and "false".
class ConversationFlow < ApplicationRecord
  belongs_to :account

  validates :name, :flow_data, presence: true

  scope :enabled, -> { where(enabled: true) }

  def nodes
    Array(flow_data['nodes'])
  end

  def edges
    Array(flow_data['edges'])
  end

  def trigger
    nodes.find { |node| node['type'] == 'trigger' }
  end

  def trigger_event
    trigger&.dig('data', 'event')
  end
end
