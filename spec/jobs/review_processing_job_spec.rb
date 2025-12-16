require 'rails_helper'

RSpec.describe ReviewProcessingJob, type: :job do
  let(:flow_token) { "token123" }
  let!(:flow_session) { create(:flow_session, flow_token: flow_token) }
  
  before do
    allow(File).to receive(:read).and_return("key")
    allow(ENV).to receive(:fetch).and_return("private.pem")
    allow(OpenSSL::PKey::RSA).to receive(:new).and_return(instance_double(OpenSSL::PKey::RSA))
  end

  describe '#perform' do
    it 'decrypts data, saves review, updates session, and triggers RAG' do
      # Mock Decryptor
      mock_decryptor = instance_double(Security::FlowDecryptorService)
      allow(Security::FlowDecryptorService).to receive(:new).and_return(mock_decryptor)
      allow(mock_decryptor).to receive(:call).and_return({ 'flow_token' => flow_token, 'rating' => 5 })

      expect(StartConversationJob).to receive(:perform_later).with(session_id: flow_session.id)

      described_class.perform_now(
        encrypted_flow_data: 'enc',
        encrypted_aes_key: 'key',
        initial_vector: 'iv'
      )

      flow_session.reload
      expect(flow_session.status).to eq('product_complete')
      expect(flow_session.step).to eq(2)
      
      review = Review.last
      expect(review.rating).to eq(5)
      expect(review.flow_session).to eq(flow_session)
    end

    it 'logs error if decryption fails' do
       # Mock Decryptor Fail
      allow_any_instance_of(Security::FlowDecryptorService).to receive(:call).and_return(nil)
      allow(Rails.logger).to receive(:error)
      
      described_class.perform_now(
        encrypted_flow_data: 'enc',
        encrypted_aes_key: 'key',
        initial_vector: 'iv'
      )
      
      expect(Rails.logger).to have_received(:error).with("Failed to decrypt flow data")
    end
  end
end
