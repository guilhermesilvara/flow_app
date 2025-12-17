# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Starting Seeds..."

# Cleanup
puts "Cleaning up existing data..."
Review.destroy_all
Message.destroy_all
Conversation.destroy_all
FlowSession.destroy_all
Customer.destroy_all
WhatsappPhoneNumber.destroy_all
WhatsappFlow.destroy_all
WhatsappTemplate.destroy_all
WhatsappBusinessAccount.destroy_all
Store.destroy_all
User.destroy_all

# Users
puts "Creating Users..."
User.create!(email: "admin@flowapp.com", password: "password123", password_confirmation: "password123")

# Store 1: OpenAI
puts "Creating Store: Pizza Planet (OpenAI)..."
store_openai = Store.create!(
  name: "Pizza Planet",
  system_prompt: "You are an enthusiastic pizza ordering assistant for Pizza Planet. You love emojis and are very helpful. Menu: Pepperoni ($15), Cheese ($12), Veggie ($14).",
  ai_config: { 
    "provider" => "openai", 
    "model" => "gpt-4o",
    "api_key" => ENV['OPENAI_ACCESS_TOKEN'] # Will be nil if not set, handled by service fallback or error
  },
  whatsapp_config: { "phone_number_id" => "123456" }
)

puts "Creating WABA for Pizza Planet..."
waba_openai = WhatsappBusinessAccount.create!(
  store: store_openai,
  waba_id: "waba_123_openai",
  name: "Pizza Planet WABA",
  timezone_id: "America/Sao_Paulo",
  currency: "BRL",
  access_token: "placeholder_token"
)

WhatsappPhoneNumber.create!(
  whatsapp_business_account: waba_openai,
  phone_number_id: "123456",
  display_phone_number: "+5511999999999",
  verified_name: "Pizza Planet",
  quality_rating: "GREEN",
  status: "CONNECTED"
)

# Store 2: Gemini
puts "Creating Store: Tech Wizard (Gemini)..."
store_gemini = Store.create!(
  name: "Tech Wizard",
  system_prompt: "You are a serious and concise technical support expert. You solve problems efficiently.",
  ai_config: { 
    "provider" => "gemini", 
    "model" => "gemini-1.5-flash",
    "api_key" => ENV['GEMINI_API_KEY'] || "placeholder_key"
  },
  whatsapp_config: { "phone_number_id" => "654321" }
)

puts "Creating WABA for Tech Wizard..."
waba_gemini = WhatsappBusinessAccount.create!(
  store: store_gemini,
  waba_id: "waba_456_gemini",
  name: "Tech Wizard WABA",
  timezone_id: "America/Sao_Paulo",
  currency: "USD",
  access_token: "placeholder_token_gemini"
)

WhatsappPhoneNumber.create!(
  whatsapp_business_account: waba_gemini,
  phone_number_id: "654321",
  display_phone_number: "+5511888888888",
  verified_name: "Tech Wizard",
  quality_rating: "GREEN",
  status: "CONNECTED"
)

# Customers
puts "Creating Customers..."
customer1 = Customer.create!(
  store: store_openai,
  name: "Buzz Lightyear",
  phone_number: "+5511999999999",
  metadata: { "role" => "ranger" }
)

customer2 = Customer.create!(
  store: store_gemini,
  name: "Neo Anderson",
  phone_number: "+5511888888888",
  metadata: { "role" => "user" }
)

# Conversations
puts "Creating Conversations & Messages..."

# Chat 1 (OpenAI)
conv1 = Conversation.create!(
  store: store_openai,
  customer: customer1,
  status: "active",
  context_data: { "last_order" => "Pepperoni" }
)

Message.create!(conversation: conv1, role: "user", content: "Hi! I want a pizza.")
Message.create!(conversation: conv1, role: "assistant", content: "Ciao! 🍕 Welcome to Pizza Planet! Would you like your usual Pepperoni? 🚀")

# Chat 2 (Gemini)
conv2 = Conversation.create!(
  store: store_gemini,
  customer: customer2,
  status: "active"
)

Message.create!(conversation: conv2, role: "user", content: "My computer is not turning on.")
Message.create!(conversation: conv2, role: "assistant", content: "Check the power cable connection. Is the LED indicator lit?")

puts "✅ Seeds Finished!"
