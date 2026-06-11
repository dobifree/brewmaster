class Ingredient < ApplicationRecord
  # Tipo de ingrediente y unidad de medida.
  enum :ingredient_type, { malt: 0, hop: 1, yeast: 2, adjunct: 3 }
  enum :unit, { g: 0, ml: 1, u: 2 }

  has_many :recipe_ingredients, dependent: :restrict_with_error
  has_many :order_ingredients,  dependent: :restrict_with_error

  validates :name, presence: true
  validates :min_qty, :max_qty, :unit_cost, :added_value,
            presence: true, numericality: { greater_than_or_equal_to: 0 }
  validate  :max_greater_than_min

  scope :active, -> { where(active: true) }
  scope :by_type, ->(type) { where(ingredient_type: type) }

  # ¿La cantidad pedida cae dentro del rango permitido del ingrediente?
  def qty_in_range?(value)
    return false if value.blank?

    value.to_d >= min_qty && value.to_d <= max_qty
  end

  private

  def max_greater_than_min
    return if min_qty.blank? || max_qty.blank?

    errors.add(:max_qty, "debe ser mayor que la cantidad mínima") if max_qty <= min_qty
  end
end
