# Burbuja de chat: alinea y estiliza según el autor (usuario / asistente IA).
# El body tiene un id propio para poder anexarle fragmentos durante el streaming.
class ChatBubbleComponent < ViewComponent::Base
  def initialize(message:)
    @message = message
  end

  def dom_id
    ActionView::RecordIdentifier.dom_id(@message)
  end

  def body_id
    "#{dom_id}_body"
  end

  def assistant?
    @message.assistant?
  end

  def author_label
    assistant? ? "Maestro cervecero IA" : "Tú"
  end

  # Modelo que generó la respuesta (para mostrarlo de forma transparente).
  def model_used
    @message.metadata["model"] if assistant?
  end
end
