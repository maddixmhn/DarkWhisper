# [whisker] Walks through a flow, one step after the other
class FlowExecutionService
  MAX_STEPS = 50

  pattr_initialize [:flow!, :conversation!, { message: nil }]

  def perform
    return unless flow.enabled? && flow.trigger

    Current.executed_by = flow
    node = flow.trigger
    MAX_STEPS.times do
      node = next_node(node, run(node))
      break unless node
    end
    flow.increment!(:execution_count) # rubocop:disable Rails/SkipsModelValidations
  ensure
    Current.executed_by = nil
  end

  private

  def next_node(node, result)
    edges = flow.edges.select { |edge| edge['source'] == node['id'] }
    edge = node['type'] == 'condition' ? edges.find { |item| item['label'] == result.to_s } : edges.first
    flow.nodes.find { |item| item['id'] == edge['target'] } if edge
  end

  def run(node)
    data = node['data'] || {}
    case node['type']
    when 'condition' then met?(data)
    when 'action' then act(data)
    when 'ai_reply' then reply_with_ai(data)
    when 'send_message' then send_message(data['content'])
    end
  end

  def met?(data)
    actual = field(data['field']).to_s
    expected = data['value'].to_s
    case data['operator']
    when 'equals' then actual == expected
    when 'not_equals' then actual != expected
    when 'contains' then expected.present? && actual.downcase.include?(expected.downcase)
    when 'greater_than' then actual.to_f > expected.to_f
    when 'less_than' then actual.to_f < expected.to_f
    else false
    end
  end

  def field(name)
    case name
    when 'inbox_id' then conversation.inbox_id
    when 'status' then conversation.status
    when 'assignee_id' then conversation.assignee_id
    when 'contact_name' then conversation.contact&.name
    when 'contact_email' then conversation.contact&.email
    when 'message_content' then message&.content
    end
  end

  def act(data)
    case data['action']
    when 'assign_agent'
      agent = conversation.inbox.assignable_agents.find { |user| user.id == data['agent_id'].to_i }
      conversation.update!(assignee: agent) if agent
    when 'set_status'
      conversation.update!(status: data['status']) if Conversation.statuses.key?(data['status'])
    when 'add_label'
      conversation.add_labels([data['label']]) if data['label'].present?
    when 'remove_label'
      conversation.update_labels(conversation.label_list - [data['label']])
    end
  end

  def reply_with_ai(data)
    question = message&.content || conversation.messages.incoming.last&.content
    task = WhiskerAi::ReplyTask.new(account: conversation.account, conversation_display_id: conversation.display_id)
    task.instructions = data['prompt']
    task.rag_context = RagRetrievalService.new(query: question, account: conversation.account, limit: 3).retrieve_as_context
    result = task.perform
    send_message(result[:message]) unless result[:error]
  end

  def send_message(content)
    Messages::MessageBuilder.new(nil, conversation, { content: content, private: false }).perform if content.present?
  end
end
