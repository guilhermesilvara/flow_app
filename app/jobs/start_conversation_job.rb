class StartConversationJob < ApplicationJob
  queue_as :default

  def perform(session_id:)
    session = FlowSession.find(session_id)
    store = session.store
    customer = session.customer

    # 1. Create or Reuse Conversation
    conversation = Conversation.find_or_create_by(store: store, customer_id: customer.id) # Assuming customer_id is used or customer obj

    # 2. Initialize Context
    conversation.update!(context_data: {
      state: "listening_for_product_details",
      product_id: session.product_id
    })

    # 3. Generate Initial Prompt
    ai_service = Ai::ConversationService.new(store: store, conversation: conversation)
    # Fetch latest review rating
    rating = Review.find_by(flow_session: session)&.rating || 5

    message_text = ai_service.generate_initial_prompt(rating)

    # 4. Send Message via WhatsApp
    # Mocking sender
    Rails.logger.info("RAG Started. Sending to #{customer.phone_number}: #{message_text}")
    # Whatsapp::SenderService.new.send_text(customer.phone_number, message_text)
  end
end
