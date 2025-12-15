class AddAiConfigToStores < ActiveRecord::Migration[7.2]
  def change
    add_column :stores, :ai_config, :jsonb, default: { provider: 'openai', model: 'gpt-4o' }
  end
end
