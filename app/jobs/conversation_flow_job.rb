class ConversationFlowJob < ApplicationJob
  queue_as :low

  def perform(flow, conversation, message = nil)
    FlowExecutionService.new(flow: flow, conversation: conversation, message: message).perform
  end
end
