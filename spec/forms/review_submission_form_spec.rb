require 'rails_helper'

RSpec.describe ReviewSubmissionForm do
  let(:customer) { create(:customer) }
  let(:store) { create(:store) }
  let(:product) { create(:product) }

  describe '#submit' do
    context 'with valid attributes' do
      it 'creates a review and updates session' do
        session = create(:flow_session, flow_token: 'abc', status: 'pending')
        
        form = described_class.new(
          customer_id: customer.id,
          store_id: store.id,
          product_id: product.id,
          rating: 5,
          qualitative_feedback: 'Good',
          flow_token: 'abc'
        )

        expect { form.submit }.to change(Review, :count).by(1)
        expect(session.reload.status).to eq('product_complete')
      end
    end

    context 'with invalid attributes' do
      it 'returns false' do
        form = described_class.new(rating: 6)
        expect(form.submit).to be false
      end
    end
  end
end
