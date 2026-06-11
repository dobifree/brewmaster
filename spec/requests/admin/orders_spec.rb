require "rails_helper"

RSpec.describe "Admin::Orders", type: :request do
  let(:admin) { create(:user, :admin) }

  it "rechaza a un cliente" do
    sign_in create(:user)
    get admin_orders_path
    expect(response).to redirect_to(dashboard_path)
  end

  context "como admin" do
    before { sign_in admin }

    it "lista todos los pedidos y filtra por estado" do
      create(:order, :submitted)
      create(:order) # draft
      get admin_orders_path(status: "submitted")
      expect(response).to have_http_status(:ok)
    end

    it "muestra el detalle de un pedido" do
      order = create(:order, :submitted)
      create(:order_ingredient, order: order, ingredient: create(:ingredient))
      get admin_order_path(order)
      expect(response).to have_http_status(:ok)
    end

    describe "PATCH advance" do
      it "avanza el estado un paso" do
        order = create(:order, :submitted)
        patch advance_admin_order_path(order, status: "confirmed")
        expect(order.reload).to be_confirmed
      end

      it "rechaza saltarse pasos" do
        order = create(:order, :submitted)
        patch advance_admin_order_path(order, status: "delivered")
        expect(order.reload).to be_submitted
        follow_redirect!
        expect(response.body).to include("no permitida")
      end
    end
  end
end
