require 'rails_helper'

RSpec.describe StartConversationJob, type: :job do
  let(:session) { create(:flow_session) }
  let!(:review) { create(:review, flow_session: session, rating: 5, store: session.store, customer: session.customer) }

  describe '#perform' do
    it 'creates conversation, initializes context, and sends message' do
      allow(Rails.logger).to receive(:info)
      
      expect {
        described_class.perform_now(session_id: session.id)
      }.to change(Conversation, :count).by(1)

      expect(Rails.logger).to have_received(:info).with(/RAG Started/)

      conversation = Conversation.last
      expect(conversation.context_data['state']).to eq('listening_for_product_details')
      expect(conversation.context_data['product_id']).to eq(session.product_id)
    end
  end
end
