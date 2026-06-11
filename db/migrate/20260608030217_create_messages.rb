class CreateMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :messages, id: :uuid do |t|
      t.references :conversation, null: false, foreign_key: true, type: :uuid
      t.integer :role, null: false, default: 0
      t.text    :content, null: false, default: ""
      t.jsonb   :metadata, null: false, default: {}

      t.timestamps
    end

    add_index :messages, [ :conversation_id, :created_at ]
  end
end
