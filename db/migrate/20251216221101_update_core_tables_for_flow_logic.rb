class UpdateCoreTablesForFlowLogic < ActiveRecord::Migration[7.2]
  def change
    # FlowSession Updates
    add_reference :flow_sessions, :store, null: false, foreign_key: true
    change_column_null :flow_sessions, :product_id, true

    # Review Updates
    add_reference :reviews, :store, null: false, foreign_key: true
    rename_column :reviews, :comment, :qualitative_feedback
    
    # Ensure Conversation has context (it's context_data in schema, maybe alias or just keep as is)
    # No changes needed for Conversation schema as context_data JSONB exists.
  end
end
