# Por defecto, ningún motor de IA está disponible en los tests (evita llamadas de red
# a Anthropic u Ollama). Cada spec que lo necesite los habilita explícitamente.
RSpec.configure do |config|
  config.before do
    allow(AnthropicChatStreamer).to receive(:available?).and_return(false)
    allow(OllamaChatStreamer).to receive(:available?).and_return(false)
  end
end
