class AddDetailsToCustomers < ActiveRecord::Migration[7.2]
  def change
    add_reference :customers, :store, null: false, foreign_key: true
    add_index :customers, [:store_id, :phone_number], unique: true
    add_column :customers, :metadata, :jsonb, default: {}
  end
end
