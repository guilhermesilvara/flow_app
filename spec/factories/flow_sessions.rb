FactoryBot.define do
  factory :flow_session do
    association :customer
    association :store
    association :product
    flow_token { SecureRandom.uuid }
    step { 1 }
    status { 'pending' }
  end
end
