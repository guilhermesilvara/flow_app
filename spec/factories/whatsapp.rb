FactoryBot.define do
  factory :whatsapp_business_account do
    store
    waba_id { Faker::Number.unique.number(digits: 15).to_s }
    name { "#{Faker::Company.name} WABA" }
    timezone_id { "America/Sao_Paulo" }
    currency { "BRL" }
    message_template_namespace { Faker::Internet.uuid }
    access_token { "EAAG..." }
  end

  factory :whatsapp_phone_number do
    whatsapp_business_account
    phone_number_id { Faker::Number.unique.number(digits: 15).to_s }
    display_phone_number { "+55119#{Faker::Number.number(digits: 8)}" }
    verified_name { Faker::Company.name }
    quality_rating { "GREEN" }
    status { "CONNECTED" }
  end

  factory :whatsapp_template do
    whatsapp_business_account
    template_id { Faker::Number.unique.number(digits: 15).to_s }
    name { "hello_world_#{Faker::Number.number(digits: 4)}" }
    language { "en_US" }
    status { "APPROVED" }
    category { "MARKETING" }
    components { [{ type: "BODY", text: "Hello {{1}}" }] }
  end

  factory :whatsapp_flow do
    whatsapp_business_account
    flow_id { Faker::Number.unique.number(digits: 15).to_s }
    name { "survey_flow_#{Faker::Number.number(digits: 4)}" }
    status { "PUBLISHED" }
    categories { ["SURVEY"] }
    validation_errors { [] }
    json_body { { version: "3.0", screens: [] } }
  end
end
