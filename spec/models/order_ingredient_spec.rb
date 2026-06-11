require "rails_helper"

RSpec.describe OrderIngredient, type: :model do
  it "tiene factory válida" do
    expect(build(:order_ingredient)).to be_valid
  end

  describe "snapshot de costo" do
    it "congela unit_cost_snapshot desde el ingrediente al crear" do
      ingredient = create(:ingredient, unit_cost: 0.004)
      line = create(:order_ingredient, ingredient: ingredient, quantity: 1000)
      expect(line.unit_cost_snapshot).to eq(0.004)
    end

    it "no cambia aunque luego cambie el precio del ingrediente" do
      ingredient = create(:ingredient, unit_cost: 0.004)
      line = create(:order_ingredient, ingredient: ingredient, quantity: 1000)
      ingredient.update!(unit_cost: 0.010)
      expect(line.reload.unit_cost_snapshot).to eq(0.004)
    end
  end

  describe "validación de rango min/max" do
    let(:ingredient) { create(:ingredient, min_qty: 100, max_qty: 5000) }

    it "acepta cantidades dentro del rango" do
      expect(build(:order_ingredient, ingredient: ingredient, quantity: 1000)).to be_valid
    end

    it "rechaza por debajo del mínimo" do
      expect(build(:order_ingredient, ingredient: ingredient, quantity: 50)).not_to be_valid
    end

    it "rechaza por encima del máximo" do
      expect(build(:order_ingredient, ingredient: ingredient, quantity: 6000)).not_to be_valid
    end
  end

  it "recalcula el costo del pedido al guardarse" do
    order = create(:order)
    ingredient = create(:ingredient, added_value: 0.008)
    expect {
      create(:order_ingredient, order: order, ingredient: ingredient, quantity: 1000)
    }.to change { order.reload.estimated_cost }.from(0).to(8.0)
  end

  it "no permite el mismo ingrediente dos veces en el pedido" do
    order = create(:order)
    ingredient = create(:ingredient)
    create(:order_ingredient, order: order, ingredient: ingredient, quantity: 1000)
    expect(build(:order_ingredient, order: order, ingredient: ingredient, quantity: 1000)).not_to be_valid
  end
end
