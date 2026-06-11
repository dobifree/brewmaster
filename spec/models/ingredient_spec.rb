require "rails_helper"

RSpec.describe Ingredient, type: :model do
  it "tiene factory válida" do
    expect(build(:ingredient)).to be_valid
  end

  describe "validaciones" do
    it "requiere nombre" do
      expect(build(:ingredient, name: nil)).not_to be_valid
    end

    it "exige max_qty mayor que min_qty" do
      expect(build(:ingredient, min_qty: 500, max_qty: 500)).not_to be_valid
    end

    it "rechaza costos negativos" do
      expect(build(:ingredient, unit_cost: -1)).not_to be_valid
      expect(build(:ingredient, added_value: -1)).not_to be_valid
    end
  end

  describe "enums" do
    it "soporta los 4 tipos" do
      expect(Ingredient.ingredient_types.keys).to match_array(%w[malt hop yeast adjunct])
    end

    it "soporta las unidades g/ml/u" do
      expect(Ingredient.units.keys).to match_array(%w[g ml u])
    end
  end

  describe "#qty_in_range?" do
    let(:ingredient) { build(:ingredient, min_qty: 100, max_qty: 5000) }

    it "acepta valores dentro del rango" do
      expect(ingredient.qty_in_range?(1000)).to be(true)
    end

    it "rechaza por debajo del mínimo y por encima del máximo" do
      expect(ingredient.qty_in_range?(50)).to be(false)
      expect(ingredient.qty_in_range?(6000)).to be(false)
    end

    it "rechaza valores en blanco" do
      expect(ingredient.qty_in_range?(nil)).to be(false)
    end
  end

  describe "scope .active" do
    it "excluye los inactivos" do
      activo = create(:ingredient)
      create(:ingredient, :inactive)
      expect(Ingredient.active).to contain_exactly(activo)
    end
  end
end
