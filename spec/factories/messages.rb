FactoryBot.define do
  factory :message do
    association :conversation
    role { %w[user assistant system].sample }
    content { Faker::Lorem.sentence }
    metadata { {} }
  end
end
