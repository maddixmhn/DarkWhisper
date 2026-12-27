# [whisker] Answers the customer when the inbox has AI replies on and nobody from the team is there.
class AiAutoReplyService
  pattr_initialize [:message!]

  delegate :conversation, :account, :inbox, to: :message

  def perform
    return unless should_reply?

    result = WhiskerAi::ReplyTask.new(account: account, conversation_display_id: conversation.display_id).tap do |task|
      task.rag_context = RagRetrievalService.new(query: message.content, account: account, limit: 3).retrieve_as_context
    end.perform
    return if result[:error] || result[:message].blank? || !latest_message?

    Messages::MessageBuilder.new(nil, conversation, { content: result[:message], private: false }).perform
  end

  private

  def should_reply?
    message.incoming? && message.content.present? && inbox.ai_auto_reply? && !conversation.resolved? && !conversation.snoozed? &&
      conversation.assignee_id.nil? && latest_message? && nobody_online?
  end

  # A customer who writes three lines gets one answer, and never one that a colleague has already overtaken.
  def latest_message?
    !conversation.messages.where(message_type: [:incoming, :outgoing], private: false).exists?(['id > ?', message.id])
  end

  def nobody_online?
    online = OnlineStatusTracker.get_available_users(account.id).select { |_id, status| status == 'online' }.keys.map(&:to_i)
    (online & inbox.inbox_members.pluck(:user_id)).empty?
  end
end
