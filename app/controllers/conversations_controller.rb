class ConversationsController < ApplicationController
  before_action :set_conversation, only: :show

  def index
    @conversations = current_user.conversations.recent
  end

  def show
    @messages = @conversation.messages.chronological
  end

  # Crea una conversación general o, si llega order_id, atada a un pedido.
  def create
    @conversation = current_user.conversations.new(mode: :general)

    if (order = current_user.orders.find_by(id: params[:order_id]))
      @conversation.order = order
      @conversation.mode = :order_context
    end

    @conversation.save!
    redirect_to @conversation
  end

  private

  def set_conversation
    @conversation = current_user.conversations.find(params[:id])
  end
end
