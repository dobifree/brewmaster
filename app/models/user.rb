class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Roles: el cliente final (default) y el admin/productor con acceso total.
  enum :role, { client: 0, admin: 1 }, default: :client

  # Datos propios del cliente
  has_many :orders, dependent: :destroy
  has_many :recipes, dependent: :destroy
  has_many :conversations, dependent: :destroy

  validates :name, length: { maximum: 100 }, allow_blank: true

  def display_name
    name.presence || email.split("@").first
  end
end
