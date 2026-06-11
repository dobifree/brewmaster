class CreateOrderIngredients < ActiveRecord::Migration[8.1]
  def change
    create_table :order_ingredients, id: :uuid do |t|
      t.references :order, null: false, foreign_key: true, type: :uuid
      t.references :ingredient, null: false, foreign_key: true, type: :uuid
      t.decimal :quantity, null: false, precision: 10, scale: 2
      # Congela el precio al momento del pedido (historial de costos correcto).
      t.decimal :unit_cost_snapshot, null: false, precision: 10, scale: 4

      t.timestamps
    end

    add_index :order_ingredients, [ :order_id, :ingredient_id ], unique: true
  end
end
