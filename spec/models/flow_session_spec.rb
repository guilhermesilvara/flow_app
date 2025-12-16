require 'rails_helper'

RSpec.describe FlowSession, type: :model do
  describe 'associations' do
    it { should belong_to(:customer) }
    it { should belong_to(:store) }
    it { should belong_to(:product).optional }
  end

  describe 'validations' do
    subject { create(:flow_session) }
    it { should validate_presence_of(:flow_token) }
    it { should validate_uniqueness_of(:flow_token) }
    it { should validate_presence_of(:step) }
    it { should validate_presence_of(:status) }
    it { should validate_inclusion_of(:status).in_array(%w[pending product_complete store_complete expired]) }
  end
end
