require "rails_helper"

RSpec.describe "Admin::Recipes", type: :request do
  let(:admin) { create(:user, :admin) }

  it "rechaza a un cliente" do
    sign_in create(:user)
    get admin_recipes_path
    expect(response).to redirect_to(dashboard_path)
  end

  context "como admin" do
    before { sign_in admin }

    it "lista recetas públicas" do
      create(:recipe, :admin_template, name: "IPA de la Casa")
      get admin_recipes_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("IPA de la Casa")
    end

    it "renderiza los formularios new y edit (nested-form)" do
      get new_admin_recipe_path
      expect(response).to have_http_status(:ok)
      recipe = create(:recipe, :admin_template)
      create(:recipe_ingredient, recipe: recipe, ingredient: create(:ingredient))
      get edit_admin_recipe_path(recipe)
      expect(response).to have_http_status(:ok)
    end

    it "crea una receta pública con ingredientes anidados" do
      ingredient = create(:ingredient)
      expect {
        post admin_recipes_path, params: { recipe: {
          name: "Stout de Avena", style: "Oatmeal Stout", origin: "fixed", is_public: true,
          recipe_ingredients_attributes: [ { ingredient_id: ingredient.id, default_qty: 1500 } ]
        } }
      }.to change(Recipe, :count).by(1)

      recipe = Recipe.last
      expect(recipe.user).to be_nil
      expect(recipe).to be_is_public
      expect(recipe.ingredients).to include(ingredient)
    end

    it "no crea una receta sin nombre" do
      expect {
        post admin_recipes_path, params: { recipe: { name: "", origin: "fixed", is_public: true } }
      }.not_to change(Recipe, :count)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "elimina una receta" do
      recipe = create(:recipe, :admin_template)
      expect {
        delete admin_recipe_path(recipe)
      }.to change(Recipe, :count).by(-1)
    end
  end
end
