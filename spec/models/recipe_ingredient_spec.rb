require "rails_helper"

RSpec.describe RecipeIngredient, type: :model do
  it "tiene factory válida" do
    expect(build(:recipe_ingredient)).to be_valid
  end

  it "rechaza cantidad negativa" do
    expect(build(:recipe_ingredient, default_qty: -1)).not_to be_valid
  end

  it "no permite el mismo ingrediente dos veces en una receta" do
    recipe = create(:recipe)
    ingredient = create(:ingredient)
    create(:recipe_ingredient, recipe: recipe, ingredient: ingredient)
    dup = build(:recipe_ingredient, recipe: recipe, ingredient: ingredient)
    expect(dup).not_to be_valid
  end
end
