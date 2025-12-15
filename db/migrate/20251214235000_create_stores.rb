class CreateStores < ActiveRecord::Migration[7.2]
  def change
    create_table :stores do |t|
      t.string :name
      t.jsonb :whatsapp_config, default: {}
      t.text :system_prompt

      t.timestamps
    end
  end
end
