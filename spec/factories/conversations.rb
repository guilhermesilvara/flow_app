FactoryBot.define do
  factory :conversation do
    association :customer
    association :store
    status { %w[active closed].sample }
    context_data { { "topic" => "feedback" } }
  end
end
