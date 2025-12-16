class ReviewProcessingJob < ApplicationJob
  queue_as :default

  def perform(encrypted_flow_data:, encrypted_aes_key:, initial_vector:)
    # 1. Decrypt Data
    decryptor = Security::FlowDecryptorService.new(
      encrypted_flow_data: encrypted_flow_data,
      encrypted_aes_key: encrypted_aes_key,
      initial_vector: initial_vector
    )

    decrypted_data = decryptor.call

    unless decrypted_data
      Rails.logger.error("Failed to decrypt flow data")
      return
    end

    # 2. Extract Data
    # Assuming standard Flow JSON structure
    flow_token = decrypted_data["flow_token"]
    rating = decrypted_data["rating"].to_i # or payload keys

    unless flow_token
      Rails.logger.error("Flow token missing in decrypted data")
      return
    end

    # 3. Locate Session
    session = FlowSession.find_by(flow_token: flow_token)

    unless session
      Rails.logger.error("FlowSession not found for token: #{flow_token}")
      return
    end

    # 4. Save Review & Update Session
    # Using form object ideally, or direct update for simplicity if just rating
    ActiveRecord::Base.transaction do
      review = Review.find_or_initialize_by(
        flow_session: session,
        store: session.store,
        customer: session.customer
      )
      review.product = session.product
      review.rating = rating
      review.save!

      session.update!(status: "product_complete", step: 2)
    end

    # 5. Trigger RAG
    StartConversationJob.perform_later(session_id: session.id)
  end
end
