require "rails_helper"

RSpec.describe "Admin::Dashboard", type: :request do
  it "muestra métricas al admin" do
    admin = create(:user, :admin)
    order = create(:order, :submitted)
    create(:order_ingredient, order: order, ingredient: create(:ingredient, name: "Malta Top"))

    sign_in admin
    get admin_root_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Pedidos por estado")
    expect(response.body).to include("Malta Top")
  end
end
