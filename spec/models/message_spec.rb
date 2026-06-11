require "rails_helper"

RSpec.describe Message, type: :model do
  it "tiene factory válida" do
    expect(build(:message)).to be_valid
  end

  it "exige contenido en mensajes del usuario" do
    expect(build(:message, role: :user, content: "")).not_to be_valid
  end

  it "permite que el mensaje del asistente empiece vacío (streaming)" do
    expect(build(:message, role: :assistant, content: "")).to be_valid
  end

  it "actualiza last_message_at de la conversación al crearse" do
    conversation = create(:conversation, last_message_at: nil)
    create(:message, conversation: conversation)
    expect(conversation.reload.last_message_at).to be_present
  end
end
