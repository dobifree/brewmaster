class OrderIngredient < ApplicationRecord
  belongs_to :order
  belongs_to :ingredient

  # Congela el costo unitario del productor al momento de agregar la línea.
  before_validation :snapshot_unit_cost, on: :create

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :unit_cost_snapshot, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :ingredient_id, uniqueness: { scope: :order_id, message: "ya está en el pedido" }
  validate  :quantity_within_ingredient_range

  # Recalcula el costo del pedido cuando cambian sus líneas (solo en borrador).
  after_save    :refresh_order_cost
  after_destroy :refresh_order_cost

  # Valor de venta de la línea = valor agregado × cantidad.
  def line_value
    quantity.to_d * ingredient.added_value
  end

  # Costo del productor congelado = snapshot × cantidad.
  def line_cost
    quantity.to_d * unit_cost_snapshot.to_d
  end

  private

  def snapshot_unit_cost
    self.unit_cost_snapshot ||= ingredient&.unit_cost
  end

  def quantity_within_ingredient_range
    return if quantity.blank? || ingredient.nil?
    return if ingredient.qty_in_range?(quantity)

    errors.add(:quantity,
      "debe estar entre #{ingredient.min_qty} y #{ingredient.max_qty} #{ingredient.unit}")
  end

  def refresh_order_cost
    order.recalculate_estimated_cost!
  rescue ActiveRecord::RecordNotFound
    # El pedido fue eliminado junto con sus líneas; nada que recalcular.
  end
end
