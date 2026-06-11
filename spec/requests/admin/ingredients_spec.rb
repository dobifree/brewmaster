require "rails_helper"

RSpec.describe "Admin::Ingredients", type: :request do
  let(:admin) { create(:user, :admin) }

  describe "autorización" do
    it "rechaza a un cliente" do
      sign_in create(:user)
      get admin_ingredients_path
      expect(response).to redirect_to(dashboard_path)
    end

    it "rechaza a un visitante" do
      get admin_ingredients_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "como admin" do
    before { sign_in admin }

    it "lista los ingredientes" do
      create(:ingredient, name: "Malta Demo")
      get admin_ingredients_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Malta Demo")
    end

    it "renderiza los formularios new y edit" do
      get new_admin_ingredient_path
      expect(response).to have_http_status(:ok)
      get edit_admin_ingredient_path(create(:ingredient))
      expect(response).to have_http_status(:ok)
    end

    it "crea un ingrediente válido" do
      expect {
        post admin_ingredients_path, params: { ingredient: {
          name: "Lúpulo Nuevo", ingredient_type: "hop", unit: "g",
          min_qty: 5, max_qty: 80, unit_cost: 0.08, added_value: 0.18, active: true
        } }
      }.to change(Ingredient, :count).by(1)
      expect(response).to redirect_to(admin_ingredients_path)
    end

    it "rechaza datos inválidos (max <= min)" do
      expect {
        post admin_ingredients_path, params: { ingredient: {
          name: "Malo", ingredient_type: "malt", unit: "g",
          min_qty: 100, max_qty: 100, unit_cost: 0.1, added_value: 0.2
        } }
      }.not_to change(Ingredient, :count)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "actualiza un ingrediente" do
      ingredient = create(:ingredient)
      patch admin_ingredient_path(ingredient), params: { ingredient: { name: "Renombrado" } }
      expect(ingredient.reload.name).to eq("Renombrado")
    end

    it "elimina un ingrediente sin uso" do
      ingredient = create(:ingredient)
      expect {
        delete admin_ingredient_path(ingredient)
      }.to change(Ingredient, :count).by(-1)
    end
  end
end
