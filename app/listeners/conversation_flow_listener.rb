# [whisker] Starts the account's flows. The keys are the trigger names of the flow editor.
class ConversationFlowListener < BaseListener
  def conversation_created(event)
    start('conversation_created', event, event.data[:conversation])
  end

  def conversation_status_changed(event)
    start('conversation_status_changed', event, event.data[:conversation])
  end

  def assignee_changed(event)
    start('conversation_assigned', event, event.data[:conversation])
  end

  def message_created(event)
    message = event.data[:message]
    start('message_created', event, message.conversation, message) if message.incoming?
  end

  private

  def start(name, event, conversation, message = nil)
    # What a flow changes must not start flows again.
    return if event.data[:performed_by].is_a?(ConversationFlow)

    conversation.account.conversation_flows.enabled.each do |flow|
      ConversationFlowJob.perform_later(flow, conversation, message) if flow.trigger_event == name
    end
  end
end
