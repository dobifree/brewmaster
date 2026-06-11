# Resumen del pedido: costo estimado, nº de líneas, validez y botón de envío.
# Se renderiza dentro de un dom_id fijo para poder reemplazarlo con Turbo Streams.
class OrderSummaryComponent < ViewComponent::Base
  def initialize(order:)
    @order = order
  end

  def dom_id
    "order_summary"
  end

  def lines_count
    @order.order_ingredients.size
  end

  def submittable?
    @order.submittable?
  end
end
