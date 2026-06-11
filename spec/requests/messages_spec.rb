require "rails_helper"

RSpec.describe "Messages", type: :request do
  let(:user) { create(:user) }
  let(:conversation) { create(:conversation, user: user) }
  before { sign_in user }

  it "crea el mensaje del usuario y un placeholder del asistente, y encola el job" do
    expect {
      post conversation_messages_path(conversation),
        params: { message: { content: "¿Qué malta uso para una stout?" } }
    }.to change { conversation.messages.count }.by(2)
      .and have_enqueued_job(StreamAssistantReplyJob)

    roles = conversation.messages.chronological.pluck(:role)
    expect(roles).to eq(%w[user assistant])
  end

  it "rechaza contenido vacío" do
    post conversation_messages_path(conversation), params: { message: { content: "  " } }
    expect(response).to have_http_status(:unprocessable_content)
  end
end
