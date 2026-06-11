require "rails_helper"

RSpec.describe StreamAssistantReplyJob, type: :job do
  let(:conversation) { create(:conversation) }
  let!(:user_msg) { create(:message, conversation: conversation, role: :user, content: "Hola") }
  let!(:assistant_msg) { create(:message, :assistant, conversation: conversation, content: "") }

  context "sin ningún motor disponible" do
    # Ambos quedan deshabilitados por el stub global (spec/support/chat_engines.rb).
    it "finaliza con un aviso claro" do
      described_class.perform_now(assistant_msg.id)
      expect(assistant_msg.reload.content).to include("no está disponible")
    end
  end

  context "con Claude (Anthropic) disponible" do
    let(:streamer) { instance_double(AnthropicChatStreamer, model_label: AnthropicChatStreamer::MODEL) }

    before do
      allow(AnthropicChatStreamer).to receive(:available?).and_return(true)
      allow(AnthropicChatStreamer).to receive(:new).and_return(streamer)
      allow(streamer).to receive(:stream) do |&block|
        block.call("Para una stout ")
        block.call("usa malta chocolate.")
        "Para una stout usa malta chocolate."
      end
    end

    it "persiste el texto acumulado y el modelo en metadata" do
      described_class.perform_now(assistant_msg.id)
      reloaded = assistant_msg.reload
      expect(reloaded.content).to eq("Para una stout usa malta chocolate.")
      expect(reloaded.metadata["model"]).to eq(AnthropicChatStreamer::MODEL)
    end
  end

  context "con Ollama (sin API key de Anthropic)" do
    let(:streamer) { instance_double(OllamaChatStreamer, model_label: "ollama/llama3.2") }

    before do
      allow(OllamaChatStreamer).to receive(:available?).and_return(true)
      allow(OllamaChatStreamer).to receive(:new).and_return(streamer)
      allow(streamer).to receive(:stream) do |&block|
        block.call("Con Citra ")
        block.call("tu IPA será tropical.")
        "Con Citra tu IPA será tropical."
      end
    end

    it "usa el motor local y guarda su modelo" do
      described_class.perform_now(assistant_msg.id)
      reloaded = assistant_msg.reload
      expect(reloaded.content).to eq("Con Citra tu IPA será tropical.")
      expect(reloaded.metadata["model"]).to eq("ollama/llama3.2")
    end
  end

  context "si el motor falla" do
    before do
      allow(AnthropicChatStreamer).to receive(:available?).and_return(true)
      allow(AnthropicChatStreamer).to receive(:new).and_raise(StandardError, "boom")
    end

    it "finaliza con un mensaje de error amable" do
      described_class.perform_now(assistant_msg.id)
      expect(assistant_msg.reload.content).to include("problema")
    end
  end
end
