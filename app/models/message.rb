class Message < ApplicationRecord
  belongs_to :conversation

  # Autor del mensaje dentro de la conversación.
  enum :role, { user: 0, assistant: 1 }

  # El mensaje del usuario debe tener contenido; el del asistente puede empezar
  # vacío y llenarse mientras llega el streaming.
  validates :content, presence: true, if: :user?

  after_create_commit :touch_conversation

  scope :chronological, -> { order(:created_at) }

  private

  def touch_conversation
    conversation.update_column(:last_message_at, created_at)
  end
end
