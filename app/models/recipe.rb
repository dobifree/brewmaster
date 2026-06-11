class Recipe < ApplicationRecord
  # user_id nulo = receta pública creada por el admin/productor.
  belongs_to :user, optional: true

  # Origen de la receta: fija del admin, personalizada, o generada por la IA.
  enum :origin, { fixed: 0, custom: 1, ai_generated: 2 }

  has_many :recipe_ingredients, dependent: :destroy
  has_many :ingredients, through: :recipe_ingredients
  has_many :orders, dependent: :nullify

  accepts_nested_attributes_for :recipe_ingredients, allow_destroy: true,
    reject_if: ->(attrs) { attrs[:ingredient_id].blank? }

  validates :name, presence: true

  scope :public_catalog, -> { where(is_public: true) }
  scope :owned_by, ->(user) { where(user: user) }

  def admin_template?
    user_id.nil?
  end
end
