# Encapsula el SDK oficial de Anthropic para el chat del maestro cervecero.
# Aísla la dependencia para poder mockearla en tests (sin tocar la red).
class AnthropicChatStreamer
  MODEL = "claude-sonnet-4-6"
  MAX_TOKENS = 1500

  class << self
    def api_key
      Rails.application.credentials.dig(:anthropic, :api_key).presence ||
        ENV["ANTHROPIC_API_KEY"].presence
    end

    def available?
      api_key.present?
    end
  end

  def initialize(system:, messages:)
    @system = system
    @messages = messages
  end

  def model_label
    MODEL
  end

  # Hace streaming y yieldea cada fragmento de texto; devuelve el texto acumulado.
  def stream
    client = Anthropic::Client.new(api_key: self.class.api_key)
    response = client.messages.stream(
      model: MODEL,
      max_tokens: MAX_TOKENS,
      system_: @system,
      messages: @messages
    )
    response.text.each { |delta| yield delta }
    response.accumulated_text
  end

  # Respuesta completa sin streaming (para resúmenes).
  def complete
    client = Anthropic::Client.new(api_key: self.class.api_key)
    message = client.messages.create(
      model: MODEL,
      max_tokens: 200,
      system_: @system,
      messages: @messages
    )
    message.content.filter_map { |block| block.text if block.respond_to?(:text) }.join
  end
end
