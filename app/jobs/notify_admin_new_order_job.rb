# Notifica al admin/productor cuando un cliente envía un pedido nuevo.
# (Solid Queue). Por ahora deja traza en el log; se puede enchufar email/Slack.
class NotifyAdminNewOrderJob < ApplicationJob
  queue_as :default

  def perform(order_id)
    order = Order.find_by(id: order_id)
    return unless order&.submitted?

    Rails.logger.info(
      "[NotifyAdminNewOrder] Pedido #{order.id} de #{order.user.email} " \
      "(#{order.order_ingredients.size} ingredientes, #{order.estimated_cost}) enviado."
    )
  end
end
