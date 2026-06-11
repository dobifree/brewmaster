require "rails_helper"

RSpec.describe Recipe, type: :model do
  it "tiene factory válida" do
    expect(build(:recipe)).to be_valid
  end

  it "requiere nombre" do
    expect(build(:recipe, name: nil)).not_to be_valid
  end

  it "permite recetas sin dueño (plantillas del admin)" do
    template = build(:recipe, :admin_template)
    expect(template).to be_valid
    expect(template.admin_template?).to be(true)
  end

  describe "scope .public_catalog" do
    it "devuelve solo recetas públicas" do
      publica = create(:recipe, :admin_template)
      create(:recipe, is_public: false)
      expect(Recipe.public_catalog).to contain_exactly(publica)
    end
  end

  describe "ingredientes anidados" do
    it "acepta atributos anidados de recipe_ingredients" do
      ingredient = create(:ingredient)
      recipe = create(:recipe, recipe_ingredients_attributes: [
        { ingredient_id: ingredient.id, default_qty: 1200 }
      ])
      expect(recipe.ingredients).to include(ingredient)
    end
  end
end
