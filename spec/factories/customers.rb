FactoryBot.define do
  factory :customer do
    name { Faker::Name.name }
    phone_number { Faker::PhoneNumber.cell_phone }
    association :store
    metadata { { "last_visit" => Faker::Date.backward(days: 14) } }
  end
end
