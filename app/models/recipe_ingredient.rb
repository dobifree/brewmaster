class RecipeIngredient < ApplicationRecord
  belongs_to :recipe
  belongs_to :ingredient

  validates :default_qty, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :ingredient_id, uniqueness: { scope: :recipe_id, message: "ya está en la receta" }
end
