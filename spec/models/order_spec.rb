require "rails_helper"

RSpec.describe Order, type: :model do
  it "tiene factory válida" do
    expect(build(:order)).to be_valid
  end

  describe "#recalculate_estimated_cost" do
    it "suma el valor agregado × cantidad de cada línea" do
      order = create(:order)
      malt = create(:ingredient, added_value: 0.008, min_qty: 100, max_qty: 5000)
      hop  = create(:ingredient, :hop, added_value: 0.28, min_qty: 5, max_qty: 70)
      create(:order_ingredient, order: order, ingredient: malt, quantity: 3000) # 24.0
      create(:order_ingredient, order: order, ingredient: hop,  quantity: 20)   #  5.6

      expect(order.reload.estimated_cost).to eq(29.60)
    end
  end

  describe "#submit!" do
    it "pasa de draft a submitted y marca submitted_at" do
      order = create(:order)
      create(:order_ingredient, order: order, ingredient: create(:ingredient), quantity: 1000)

      expect(order.submit!).to be(true)
      expect(order).to be_submitted
      expect(order.submitted_at).to be_present
    end

    it "no hace nada si no está en draft" do
      order = create(:order, :submitted)
      expect(order.submit!).to be(false)
    end
  end

  describe "transiciones de estado" do
    it "avanza un paso a la vez" do
      order = create(:order, :submitted)
      expect(order.can_transition_to?(:confirmed)).to be(true)
      expect(order.can_transition_to?(:delivered)).to be(false)
    end

    it "advance_to! cambia el estado válido" do
      order = create(:order, :submitted)
      expect(order.advance_to!(:confirmed)).to be(true)
      expect(order).to be_confirmed
    end

    it "rechaza saltarse pasos" do
      order = create(:order, :submitted)
      expect(order.advance_to!(:in_production)).to be(false)
    end
  end
end
