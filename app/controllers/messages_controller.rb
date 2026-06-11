class MessagesController < ApplicationController
  SUMMARY_EVERY = 6 # cada cuántos mensajes regenerar el resumen

  before_action :set_conversation

  def create
    content = message_params[:content].to_s.strip
    return head(:unprocessable_content) if content.blank?

    # 1) Mensaje del usuario + difusión inmediata.
    user_message = @conversation.messages.create!(role: :user, content: content)
    broadcast_bubble(user_message)

    # 2) Placeholder del asistente que se irá llenando con el streaming.
    assistant_message = @conversation.messages.create!(role: :assistant, content: "")
    broadcast_bubble(assistant_message)

    # 3) Encola la generación (Solid Queue) y, cada tanto, el resumen.
    StreamAssistantReplyJob.perform_later(assistant_message.id)
    maybe_summarize

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "message_form", partial: "messages/form", locals: { conversation: @conversation }
        )
      end
      format.html { redirect_to @conversation }
    end
  end

  private

  def set_conversation
    @conversation = current_user.conversations.find(params[:conversation_id])
  end

  def message_params
    params.require(:message).permit(:content)
  end

  def broadcast_bubble(message)
    Turbo::StreamsChannel.broadcast_append_to(
      @conversation, target: "messages",
      partial: "messages/bubble", locals: { message: message }
    )
  end

  def maybe_summarize
    return unless (@conversation.messages.count % SUMMARY_EVERY).zero?

    GenerateConversationSummaryJob.perform_later(@conversation.id)
  end
end
