class CreateRecipes < ActiveRecord::Migration[8.1]
  def change
    create_table :recipes, id: :uuid do |t|
      # user_id nulo = receta pública del admin/productor.
      t.references :user, null: true, foreign_key: true, type: :uuid
      t.string  :name, null: false
      t.string  :style
      t.integer :origin, null: false, default: 0
      t.boolean :is_public, null: false, default: false

      t.timestamps
    end

    add_index :recipes, :is_public
  end
end
