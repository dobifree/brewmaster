require "rails_helper"

RSpec.describe "Orders", type: :request do
  let(:user) { create(:user) }
  before { sign_in user }

  describe "GET /orders/new" do
    it "renderiza la selección de modo" do
      get new_order_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Armar desde cero")
    end
  end

  describe "POST /orders" do
    it "crea un pedido en borrador desde cero" do
      expect { post orders_path }.to change(user.orders, :count).by(1)
      expect(user.orders.last).to be_draft
      expect(response).to redirect_to(user.orders.last)
    end

    it "copia los ingredientes de una receta pública" do
      recipe = create(:recipe, :admin_template)
      ingredient = create(:ingredient, min_qty: 100, max_qty: 5000)
      create(:recipe_ingredient, recipe: recipe, ingredient: ingredient, default_qty: 1200)

      post orders_path, params: { order: { recipe_id: recipe.id } }
      order = user.orders.last
      expect(order.recipe).to eq(recipe)
      expect(order.order_ingredients.first.ingredient).to eq(ingredient)
      expect(order.order_ingredients.first.quantity).to eq(1200)
    end
  end

  describe "GET /orders/:id (builder)" do
    it "muestra el builder con la paleta de ingredientes" do
      create(:ingredient, name: "Malta Builder")
      order = create(:order, user: user)
      get order_path(order)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Resumen del pedido")
      expect(response.body).to include("Malta Builder")
    end

    it "no permite ver el pedido de otro usuario" do
      otra = create(:order)
      get order_path(otra)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /orders/:id/submit" do
    it "envía el pedido y encola la notificación al admin" do
      order = create(:order, user: user)
      create(:order_ingredient, order: order, ingredient: create(:ingredient), quantity: 1000)

      expect {
        patch submit_order_path(order)
      }.to have_enqueued_job(NotifyAdminNewOrderJob)

      expect(order.reload).to be_submitted
      expect(response).to redirect_to(order)
    end

    it "no envía un pedido sin ingredientes" do
      order = create(:order, user: user)
      patch submit_order_path(order)
      expect(order.reload).to be_draft
      follow_redirect!
      expect(response.body).to include("revisa que todas las cantidades")
    end
  end

  describe "DELETE /orders/:id" do
    it "elimina el pedido" do
      order = create(:order, user: user)
      expect { delete order_path(order) }.to change(user.orders, :count).by(-1)
    end
  end
end
