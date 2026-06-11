require "net/http"
require "json"

# Motor de chat local y gratuito vía Ollama (https://ollama.com).
# Usa la API nativa /api/chat con streaming JSONL. Misma interfaz que
# AnthropicChatStreamer para que el job no distinga el motor.
class OllamaChatStreamer
  DEFAULT_URL = "http://localhost:11434".freeze
  DEFAULT_MODEL = "llama3.2".freeze

  class << self
    def base_url
      ENV.fetch("OLLAMA_URL", DEFAULT_URL)
    end

    def model
      ENV.fetch("OLLAMA_MODEL", DEFAULT_MODEL)
    end

    # ¿Ollama está accesible? Se cachea 60s para no pinchar en cada render.
    def available?
      Rails.cache.fetch("ollama_available", expires_in: 60.seconds) { reachable? }
    end

    def reachable?
      uri = URI.join(base_url, "/api/tags")
      res = Net::HTTP.start(uri.host, uri.port, open_timeout: 1, read_timeout: 2) do |http|
        http.get(uri.request_uri)
      end
      res.is_a?(Net::HTTPSuccess)
    rescue StandardError
      false
    end
  end

  def initialize(system:, messages:)
    @system = system
    @messages = messages
  end

  def model_label
    "ollama/#{self.class.model}"
  end

  # Hace streaming y yieldea cada fragmento de texto; devuelve el texto completo.
  def stream
    uri = URI.join(self.class.base_url, "/api/chat")
    payload = {
      model: self.class.model,
      stream: true,
      messages: [ { role: "system", content: @system } ] + @messages
    }

    full = +""
    Net::HTTP.start(uri.host, uri.port, read_timeout: 180) do |http|
      request = Net::HTTP::Post.new(uri.request_uri, "Content-Type" => "application/json")
      request.body = payload.to_json

      http.request(request) do |response|
        buffer = +""
        response.read_body do |chunk|
          buffer << chunk
          # Ollama emite un objeto JSON por línea; un chunk TCP puede partir una línea.
          while (newline = buffer.index("\n"))
            line = buffer.slice!(0..newline).strip
            next if line.empty?

            data = JSON.parse(line) rescue next
            piece = data.dig("message", "content")
            if piece && !piece.empty?
              full << piece
              yield piece
            end
          end
        end
      end
    end
    full
  end
end
