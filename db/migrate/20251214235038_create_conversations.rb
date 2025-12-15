class CreateConversations < ActiveRecord::Migration[7.2]
  def change
    create_table :conversations do |t|
      t.references :customer, null: false, foreign_key: true
      t.references :store, null: false, foreign_key: true
      t.string :status, default: 'active'
      t.jsonb :context_data, default: {}

      t.timestamps
    end
  end
end
