class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      # recipe_id nulo = pedido armado desde cero (sin receta base).
      t.references :recipe, null: true, foreign_key: true, type: :uuid
      t.integer  :status, null: false, default: 0
      t.decimal  :estimated_cost, null: false, precision: 12, scale: 2, default: 0
      t.datetime :submitted_at

      t.timestamps
    end

    add_index :orders, :status
  end
end
