FactoryBot.define do
  factory :store do
    name { Faker::Company.name }
    whatsapp_config { { "api_key" => Faker::Internet.password } }
    system_prompt { Faker::Lorem.paragraph }
  end
end
