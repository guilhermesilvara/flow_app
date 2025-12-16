# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2025_12_16_224558) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "conversations", force: :cascade do |t|
    t.bigint "customer_id", null: false
    t.bigint "store_id", null: false
    t.string "status", default: "active"
    t.jsonb "context_data", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_conversations_on_customer_id"
    t.index ["store_id"], name: "index_conversations_on_store_id"
  end

  create_table "customers", force: :cascade do |t|
    t.string "phone_number"
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "store_id", null: false
    t.jsonb "metadata", default: {}
    t.index ["phone_number"], name: "index_customers_on_phone_number"
    t.index ["store_id", "phone_number"], name: "index_customers_on_store_id_and_phone_number", unique: true
    t.index ["store_id"], name: "index_customers_on_store_id"
  end

  create_table "flow_sessions", force: :cascade do |t|
    t.bigint "customer_id", null: false
    t.string "flow_token"
    t.string "status"
    t.bigint "product_id"
    t.integer "step"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "store_id", null: false
    t.index ["customer_id"], name: "index_flow_sessions_on_customer_id"
    t.index ["flow_token"], name: "index_flow_sessions_on_flow_token"
    t.index ["product_id"], name: "index_flow_sessions_on_product_id"
    t.index ["store_id"], name: "index_flow_sessions_on_store_id"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.string "role"
    t.text "content"
    t.jsonb "metadata", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id"], name: "index_messages_on_conversation_id"
  end

  create_table "products", force: :cascade do |t|
    t.string "name"
    t.string "sku"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "reviews", force: :cascade do |t|
    t.bigint "customer_id", null: false
    t.bigint "product_id", null: false
    t.integer "rating"
    t.text "qualitative_feedback"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "store_id", null: false
    t.bigint "flow_session_id", null: false
    t.index ["customer_id"], name: "index_reviews_on_customer_id"
    t.index ["flow_session_id"], name: "index_reviews_on_flow_session_id"
    t.index ["product_id"], name: "index_reviews_on_product_id"
    t.index ["store_id"], name: "index_reviews_on_store_id"
  end

  create_table "stores", force: :cascade do |t|
    t.string "name"
    t.jsonb "whatsapp_config", default: {}
    t.text "system_prompt"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "ai_config", default: {"model"=>"gpt-4o", "provider"=>"openai"}
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "jti", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["jti"], name: "index_users_on_jti", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "whatsapp_business_accounts", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.string "waba_id", null: false
    t.string "name"
    t.string "timezone_id"
    t.string "currency"
    t.string "message_template_namespace"
    t.text "access_token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id"], name: "index_whatsapp_business_accounts_on_store_id"
    t.index ["waba_id"], name: "index_whatsapp_business_accounts_on_waba_id", unique: true
  end

  create_table "whatsapp_flows", force: :cascade do |t|
    t.bigint "whatsapp_business_account_id", null: false
    t.string "flow_id", null: false
    t.string "name"
    t.string "status"
    t.jsonb "categories"
    t.jsonb "validation_errors"
    t.jsonb "json_body"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["flow_id"], name: "index_whatsapp_flows_on_flow_id", unique: true
    t.index ["whatsapp_business_account_id"], name: "index_whatsapp_flows_on_whatsapp_business_account_id"
  end

  create_table "whatsapp_phone_numbers", force: :cascade do |t|
    t.bigint "whatsapp_business_account_id", null: false
    t.string "phone_number_id", null: false
    t.string "display_phone_number"
    t.string "verified_name"
    t.string "quality_rating"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["phone_number_id"], name: "index_whatsapp_phone_numbers_on_phone_number_id", unique: true
    t.index ["whatsapp_business_account_id"], name: "index_whatsapp_phone_numbers_on_whatsapp_business_account_id"
  end

  create_table "whatsapp_templates", force: :cascade do |t|
    t.bigint "whatsapp_business_account_id", null: false
    t.string "template_id", null: false
    t.string "name"
    t.string "language"
    t.string "status"
    t.string "category"
    t.jsonb "components"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["template_id"], name: "index_whatsapp_templates_on_template_id", unique: true
    t.index ["whatsapp_business_account_id"], name: "index_whatsapp_templates_on_whatsapp_business_account_id"
  end

  add_foreign_key "conversations", "customers"
  add_foreign_key "conversations", "stores"
  add_foreign_key "customers", "stores"
  add_foreign_key "flow_sessions", "customers"
  add_foreign_key "flow_sessions", "products"
  add_foreign_key "flow_sessions", "stores"
  add_foreign_key "messages", "conversations"
  add_foreign_key "reviews", "customers"
  add_foreign_key "reviews", "flow_sessions"
  add_foreign_key "reviews", "products"
  add_foreign_key "reviews", "stores"
  add_foreign_key "whatsapp_business_accounts", "stores"
  add_foreign_key "whatsapp_flows", "whatsapp_business_accounts"
  add_foreign_key "whatsapp_phone_numbers", "whatsapp_business_accounts"
  add_foreign_key "whatsapp_templates", "whatsapp_business_accounts"
end
