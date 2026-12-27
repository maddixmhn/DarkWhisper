class AiAutoReplyJob < ApplicationJob
  queue_as :low

  def perform(message)
    AiAutoReplyService.new(message: message).perform
  end
end
