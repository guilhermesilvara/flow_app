FactoryBot.define do
  factory :review do
    association :customer
    association :store
    association :product
    rating { 5 }
    qualitative_feedback { "Great service!" }
  end
end
