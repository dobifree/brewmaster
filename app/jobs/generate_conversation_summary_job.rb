# Genera un resumen corto de la conversación y lo guarda (Solid Queue).
# Se dispara cada ciertos mensajes; si no hay API key, no hace nada.
class GenerateConversationSummaryJob < ApplicationJob
  queue_as :default

  def perform(conversation_id)
    return unless AnthropicChatStreamer.available?

    conversation = Conversation.find_by(id: conversation_id)
    return if conversation.nil? || conversation.messages.empty?

    streamer = AnthropicChatStreamer.new(
      system: "Resume en una sola frase, en español, de qué trata esta conversación cervecera.",
      messages: conversation.history_for_api
    )
    summary = streamer.complete
    conversation.update_column(:summary, summary) if summary.present?
  rescue => e
    Rails.logger.error("[GenerateConversationSummary] #{e.class}: #{e.message}")
  end
end
