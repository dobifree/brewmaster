class AddConversationToOrders < ActiveRecord::Migration[8.1]
  def change
    # Referencia circular con conversations: nullable, FK añadida tras crear ambas tablas.
    add_reference :orders, :conversation, null: true, foreign_key: true, type: :uuid
  end
end
