class Conversation < ApplicationRecord
  belongs_to :user
  belongs_to :order, optional: true # nulo = conversación general

  # general: asesor de cervezas; order_context: atado a los ingredientes de un pedido.
  enum :mode, { general: 0, order_context: 1 }

  has_many :messages, dependent: :destroy

  scope :recent, -> { order(Arel.sql("COALESCE(last_message_at, created_at) DESC")) }

  def title
    order_context? && order ? "Pedido ##{order.id.first(8)}" : "Consulta general"
  end

  # System prompt dinámico para el maestro cervecero IA. En modo order_context
  # inyecta los ingredientes y cantidades actuales del pedido.
  def system_prompt
    base = <<~PROMPT.strip
      Eres un maestro cervecero experto, cercano y didáctico. Ayudas a clientes a
      entender cómo cada ingrediente afecta el sabor, cuerpo, aroma y amargor de su
      cerveza artesanal. Responde en español, claro y conciso (máximo ~150 palabras
      salvo que pidan más). Recomienda estilos y ajustes concretos.
    PROMPT

    return base unless order_context? && order&.order_ingredients&.any?

    lines = order.order_ingredients.includes(:ingredient).map do |oi|
      "#{oi.ingredient.name} (#{oi.quantity.to_i}#{oi.ingredient.unit})"
    end.join(", ")

    <<~PROMPT.strip
      #{base}

      El cliente está armando una cerveza con: #{lines}. Explica cómo estos
      ingredientes y sus cantidades influyen en el resultado y sugiere mejoras.
    PROMPT
  end

  # Historial en el formato que espera la API de Claude (rol + contenido),
  # excluyendo mensajes vacíos (p. ej. el placeholder del asistente en curso).
  def history_for_api(exclude_id: nil)
    messages.chronological.filter_map do |m|
      next if m.id == exclude_id || m.content.blank?

      { role: m.role, content: m.content }
    end
  end
end
