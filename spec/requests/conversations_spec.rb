require "rails_helper"

RSpec.describe "Conversations", type: :request do
  let(:user) { create(:user) }
  before { sign_in user }

  describe "POST /conversations" do
    it "crea una conversación general" do
      expect { post conversations_path }.to change(user.conversations, :count).by(1)
      expect(user.conversations.last).to be_general
    end

    it "crea una conversación atada a un pedido (order_context)" do
      order = create(:order, user: user)
      post conversations_path, params: { order_id: order.id }
      conv = user.conversations.last
      expect(conv).to be_order_context
      expect(conv.order).to eq(order)
    end
  end

  describe "GET /conversations/:id" do
    it "renderiza el chat" do
      conv = create(:conversation, user: user)
      get conversation_path(conv)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Maestro cervecero IA")
    end

    it "no permite ver la conversación de otro usuario" do
      get conversation_path(create(:conversation))
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /conversations" do
    it "lista las conversaciones del usuario" do
      create(:conversation, user: user)
      get conversations_path
      expect(response).to have_http_status(:ok)
    end
  end
end
