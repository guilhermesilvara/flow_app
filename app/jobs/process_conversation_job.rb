class ProcessConversationJob < ApplicationJob
  queue_as :default

  def perform(conversation_id:, message_content:)
    conversation = Conversation.find(conversation_id)
    store = conversation.store

    # 1. Call AI Service
    ai_service = Ai::ConversationService.new(store: store, conversation: conversation)

    # Ideally fetch history from conversation messages
    history = []

    result = ai_service.process_reply(message_content, history)

    response_text = result[:response]
    command = result[:command]

    # 2. Handle Transition
    if command == :transition_to_store
      conversation.context_data["state"] = "listening_for_store_feedback"
      conversation.save!

      # Save qualitative feedback found in message_content (simplified)
      # In reality AI would extract this
      review = Review.where(customer_id: conversation.customer_id, store: store).last # simplistic lookup
      if review
        review.update!(qualitative_feedback: message_content)
      end
    end

    # 3. Send Response
    Rails.logger.info("AI Reply to Conversation ##{conversation.id}: #{response_text}")
    # Whatsapp::SenderService.new.send_text(...)
  end
end
