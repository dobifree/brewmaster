class CreateConversations < ActiveRecord::Migration[8.1]
  def change
    create_table :conversations, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      # order_id nulo = conversación general (no atada a un pedido).
      t.references :order, null: true, foreign_key: true, type: :uuid
      t.integer  :mode, null: false, default: 0
      t.datetime :last_message_at

      t.timestamps
    end
  end
end
