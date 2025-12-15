class ProcessConversationJob < ApplicationJob
  queue_as :default

  def perform(conversation_id)
    conversation = Conversation.find(conversation_id)
    
    # Call AI Service
    service = AiConversationService.new(conversation)
    response_content = service.call

    # Save Assistant Message
    conversation.messages.create!(role: "assistant", content: response_content)

    # Note: WhatsApp sending logic would go here.
    # For now, the response is stored in the database.
  end
end
