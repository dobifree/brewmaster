# Genera la respuesta del maestro cervecero IA con streaming y la difunde al
# navegador vía Turbo Streams (solid_cable). Corre en Solid Queue.
#
# Motor: Anthropic (Claude) si hay API key; si no, Ollama local (gratis);
# si ninguno está disponible, muestra un aviso.
class StreamAssistantReplyJob < ApplicationJob
  queue_as :default

  def perform(assistant_message_id)
    message = Message.find_by(id: assistant_message_id)
    return unless message&.assistant?

    conversation = message.conversation
    streamer = build_streamer(conversation, message)

    unless streamer
      finalize(message, no_engine_notice)
      return
    end

    buffer = +""
    final_text = streamer.stream do |delta|
      buffer << delta
      Turbo::StreamsChannel.broadcast_append_to(
        conversation, target: body_id(message), html: ERB::Util.html_escape(delta)
      )
    end

    finalize(message, final_text.presence || buffer.presence || "(sin respuesta)", model: streamer.model_label)
  rescue => e
    Rails.logger.error("[StreamAssistantReply] #{e.class}: #{e.message}")
    finalize(message, "Lo siento, hubo un problema al consultar al maestro cervecero IA.") if message
  end

  private

  # Selecciona el motor disponible (Claude tiene prioridad sobre el local).
  def build_streamer(conversation, message)
    system = conversation.system_prompt
    history = conversation.history_for_api(exclude_id: message.id)

    if AnthropicChatStreamer.available?
      AnthropicChatStreamer.new(system: system, messages: history)
    elsif OllamaChatStreamer.available?
      OllamaChatStreamer.new(system: system, messages: history)
    end
  end

  def finalize(message, content, model: nil)
    metadata = message.metadata.dup
    metadata["model"] = model if model
    message.update!(content: content, metadata: metadata)
    Turbo::StreamsChannel.broadcast_replace_to(
      message.conversation,
      target: ActionView::RecordIdentifier.dom_id(message),
      partial: "messages/bubble",
      locals: { message: message }
    )
  end

  def body_id(message)
    "#{ActionView::RecordIdentifier.dom_id(message)}_body"
  end

  def no_engine_notice
    "El maestro cervecero IA no está disponible ahora mismo. Configura ANTHROPIC_API_KEY " \
      "o levanta Ollama (docker compose up -d ollama) y vuelve a intentarlo."
  end
end
