require 'rails_helper'

RSpec.describe ActiveFlowSessionsQuery do
  describe '.call' do
    let!(:active_session) { create(:flow_session, status: 'pending', updated_at: 1.hour.ago) }
    let!(:expired_session) { create(:flow_session, status: 'pending', updated_at: 25.hours.ago) }
    let!(:completed_session) { create(:flow_session, status: 'store_complete') }

    it 'returns only active sessions within 24 hours' do
      results = described_class.call
      expect(results).to include(active_session)
      expect(results).not_to include(expired_session)
      expect(results).not_to include(completed_session)
    end
  end
end
