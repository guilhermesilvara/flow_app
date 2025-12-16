require 'rails_helper'

RSpec.describe Flow::ManagerService do
  let(:customer) { create(:customer) }
  let(:store) { create(:store) }
  let(:product) { create(:product) }

  describe '#start_session' do
    it 'creates a new session' do
      service = described_class.new(customer: customer, store: store, product: product)
      result = service.start_session
      
      expect(result[:success]).to be true
      expect(result[:session]).to be_persisted
      expect(result[:session].status).to eq('pending')
      expect(result[:session].step).to eq(1)
    end

    it 'returns error if missing params' do
      service = described_class.new(customer: nil, store: store)
      result = service.start_session
      expect(result[:success]).to be_falsey
    end
  end

  describe '#advance_step' do
    let!(:session) { create(:flow_session, flow_token: 'abc-123', step: 1, status: 'pending') }

    it 'advances step and status' do
      service = described_class.new
      result = service.advance_step('abc-123')
      
      expect(result[:success]).to be true
      expect(result[:session].step).to eq(2)
      expect(result[:session].status).to eq('pending') # Since 2 <= 2
    end

    it 'completes session if step > 2' do
      session.update!(step: 2)
      service = described_class.new
      result = service.advance_step('abc-123')

      expect(result[:session].step).to eq(3)
      expect(result[:session].status).to eq('store_complete')
    end
  end
end
