class CreateIngredients < ActiveRecord::Migration[8.1]
  def change
    create_table :ingredients, id: :uuid do |t|
      t.string  :name, null: false
      t.text    :description
      t.integer :ingredient_type, null: false, default: 0
      # Cantidades permitidas (g/ml/u) y costos. Escala 4 para costos finos como 0.004.
      t.decimal :min_qty,     null: false, precision: 10, scale: 2
      t.decimal :max_qty,     null: false, precision: 10, scale: 2
      t.decimal :unit_cost,   null: false, precision: 10, scale: 4
      t.decimal :added_value, null: false, precision: 10, scale: 4
      t.integer :unit, null: false, default: 0
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :ingredients, :ingredient_type
    add_index :ingredients, :active
  end
end
