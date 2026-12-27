class AiAutoReplyListener < BaseListener
  def message_created(event)
    message, = extract_message_and_account(event)
    return unless message.incoming? && message.inbox.ai_auto_reply?

    AiAutoReplyJob.set(wait: 3.seconds).perform_later(message)
  end
end
