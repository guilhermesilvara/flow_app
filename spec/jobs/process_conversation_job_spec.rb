require 'rails_helper'

RSpec.describe ProcessConversationJob, type: :job do
  let(:store) { create(:store) }
  let(:customer) { create(:customer) }
  let!(:conversation) { create(:conversation, store: store, customer_id: customer.id, context_data: { 'state' => 'listening_for_product_details' }) }
  
  describe '#perform' do
    it 'processes message and handles transition' do
      # Mock AI service to force transition
      mock_service = instance_double(Ai::ConversationService)
      allow(Ai::ConversationService).to receive(:new).and_return(mock_service)
      allow(mock_service).to receive(:process_reply).and_return({ response: "Ok", command: :transition_to_store })

      # Create a review to be updated (mocking existence)
      session = create(:flow_session, store: store, customer: customer)
      create(:review, store: store, customer: customer, flow_session: session)

      allow(Rails.logger).to receive(:info)
      
      described_class.perform_now(conversation_id: conversation.id, message_content: "Não tenho nada")
      
      expect(Rails.logger).to have_received(:info).with(/AI Reply/)

      conversation.reload
      expect(conversation.context_data['state']).to eq('listening_for_store_feedback')
      
      expect(Review.last.qualitative_feedback).to eq("Não tenho nada")
    end
  end
end
