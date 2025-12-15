class CreateFlowSessions < ActiveRecord::Migration[7.2]
  def change
    create_table :flow_sessions do |t|
      t.references :customer, null: false, foreign_key: true
      t.string :flow_token
      t.string :status
      t.references :product, null: false, foreign_key: true
      t.integer :step

      t.timestamps
    end
    add_index :flow_sessions, :flow_token
  end
end
