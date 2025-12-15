class CreateWhatsappTables < ActiveRecord::Migration[7.2]
  def change
    create_table :whatsapp_business_accounts do |t|
      t.references :store, null: false, foreign_key: true
      t.string :waba_id, null: false, index: { unique: true }
      t.string :name
      t.string :timezone_id
      t.string :currency
      t.string :message_template_namespace
      t.text :access_token
      t.timestamps
    end

    create_table :whatsapp_phone_numbers do |t|
      t.references :whatsapp_business_account, null: false, foreign_key: true
      t.string :phone_number_id, null: false, index: { unique: true }
      t.string :display_phone_number
      t.string :verified_name
      t.string :quality_rating
      t.string :status
      t.timestamps
    end

    create_table :whatsapp_templates do |t|
      t.references :whatsapp_business_account, null: false, foreign_key: true
      t.string :template_id, null: false, index: { unique: true }
      t.string :name
      t.string :language
      t.string :status
      t.string :category
      t.jsonb :components
      t.timestamps
    end

    create_table :whatsapp_flows do |t|
      t.references :whatsapp_business_account, null: false, foreign_key: true
      t.string :flow_id, null: false, index: { unique: true }
      t.string :name
      t.string :status
      t.jsonb :categories
      t.jsonb :validation_errors
      t.jsonb :json_body
      t.timestamps
    end
  end
end
