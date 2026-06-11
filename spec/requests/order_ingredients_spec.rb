require "rails_helper"

RSpec.describe "OrderIngredients (validación en vivo)", type: :request do
  let(:user) { create(:user) }
  let(:order) { create(:order, user: user) }
  let(:ingredient) { create(:ingredient, min_qty: 100, max_qty: 5000) }
  let(:turbo_headers) { { "ACCEPT" => "text/vnd.turbo-stream.html" } }

  before { sign_in user }

  describe "POST agregar ingrediente" do
    it "agrega una línea y responde con Turbo Stream" do
      expect {
        post order_order_ingredients_path(order),
          params: { order_ingredient: { ingredient_id: ingredient.id, quantity: 1000 } },
          headers: turbo_headers
      }.to change(order.order_ingredients, :count).by(1)

      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include("order_summary")
    end
  end

  describe "PATCH actualizar cantidad" do
    let!(:line) { create(:order_ingredient, order: order, ingredient: ingredient, quantity: 1000) }

    it "guarda una cantidad válida y actualiza el costo" do
      patch order_order_ingredient_path(order, line),
        params: { order_ingredient: { quantity: 2000 } }, headers: turbo_headers
      expect(line.reload.quantity).to eq(2000)
    end

    it "rechaza una cantidad fuera de rango y la marca en rojo (no guarda)" do
      patch order_order_ingredient_path(order, line),
        params: { order_ingredient: { quantity: 99999 } }, headers: turbo_headers
      expect(line.reload.quantity).to eq(1000) # sin cambios
      expect(response.body).to include("Fuera de rango")
    end
  end

  describe "DELETE quitar ingrediente" do
    let!(:line) { create(:order_ingredient, order: order, ingredient: ingredient, quantity: 1000) }

    it "elimina la línea" do
      expect {
        delete order_order_ingredient_path(order, line), headers: turbo_headers
      }.to change(order.order_ingredients, :count).by(-1)
    end
  end

  describe "pedido ya enviado" do
    it "bloquea la edición" do
      order.update!(status: :submitted, submitted_at: Time.current)
      post order_order_ingredients_path(order),
        params: { order_ingredient: { ingredient_id: ingredient.id, quantity: 1000 } }
      expect(response).to redirect_to(order)
    end
  end
end
