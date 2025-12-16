require 'rails_helper'

RSpec.describe SendProductReviewJob, type: :job do
  include ActiveJob::TestHelper

  let(:customer) { create(:customer) }
  let(:store) { create(:store) }
  let(:product) { create(:product) }
  let(:order_data) { { order_number: '123', delivery_info: 'Delivered' } }

  describe '#perform' do
    it 'creates a FlowSession and simulates sending' do
      # Allow any arguments to avoid exact string matching issues during test execution env differences
      allow(Rails.logger).to receive(:info) 
      
      expect {
        described_class.perform_now(
          customer_id: customer.id,
          store_id: store.id,
          product_id: product.id,
          order_data: order_data
        )
      }.to change(FlowSession, :count).by(1)

      expect(Rails.logger).to have_received(:info).with(/Sending Flow to/)
      
      session = FlowSession.last
      expect(session.step).to eq(1)
      expect(session.status).to eq('pending')
      expect(session.flow_token).to be_present
    end

    it 'logs error if session creation fails' do
      # Mock Flow::ManagerService failure
      allow_any_instance_of(Flow::ManagerService).to receive(:start_session).and_return(success: false, error: 'Simulated Fail')
      
      expect(Rails.logger).to receive(:error).with(/Failed to start FlowSession: Simulated Fail/)

      expect {
        described_class.perform_now(
          customer_id: customer.id,
          store_id: store.id,
          product_id: product.id,
          order_data: order_data
        )
      }.not_to change(FlowSession, :count)
    end
  end
end
