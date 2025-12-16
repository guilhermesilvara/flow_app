FactoryBot.define do
  factory :product do
    name { "Example Product" }
    sku { "SKU-#{SecureRandom.hex(4)}" }
  end
end
