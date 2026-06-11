require "rails_helper"

RSpec.describe "Recipes (cliente)", type: :request do
  let(:user) { create(:user) }
  before { sign_in user }

  describe "GET /recipes" do
    it "lista solo las recetas del usuario" do
      mine = create(:recipe, user: user, name: "Mi IPA")
      create(:recipe, name: "De otro") # otro dueño
      get recipes_path
      expect(response.body).to include("Mi IPA")
      expect(response.body).not_to include("De otro")
    end
  end

  describe "GET /recipes/:id" do
    it "muestra la receta propia" do
      recipe = create(:recipe, user: user)
      create(:recipe_ingredient, recipe: recipe, ingredient: create(:ingredient))
      get recipe_path(recipe)
      expect(response).to have_http_status(:ok)
    end

    it "no permite ver recetas ajenas" do
      get recipe_path(create(:recipe))
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /orders/:id/save_as_recipe" do
    it "crea una receta personal a partir del pedido" do
      order = create(:order, user: user)
      ingredient = create(:ingredient)
      create(:order_ingredient, order: order, ingredient: ingredient, quantity: 1200)

      expect {
        post save_as_recipe_order_path(order), params: { name: "Receta del pedido" }
      }.to change(user.recipes, :count).by(1)

      recipe = user.recipes.last
      expect(recipe.name).to eq("Receta del pedido")
      expect(recipe.recipe_ingredients.first.default_qty).to eq(1200)
    end

    it "no guarda un pedido vacío" do
      order = create(:order, user: user)
      post save_as_recipe_order_path(order)
      expect(response).to redirect_to(order)
    end
  end

  describe "DELETE /recipes/:id" do
    it "elimina la receta propia" do
      recipe = create(:recipe, user: user)
      expect { delete recipe_path(recipe) }.to change(user.recipes, :count).by(-1)
    end
  end
end
