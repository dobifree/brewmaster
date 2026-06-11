class Order < ApplicationRecord
  belongs_to :user
  belongs_to :recipe, optional: true        # nulo = armado desde cero
  belongs_to :conversation, optional: true  # contexto de chat IA opcional

  # Ciclo de vida del pedido.
  enum :status, {
    draft: 0, submitted: 1, confirmed: 2, in_production: 3, delivered: 4
  }

  has_many :order_ingredients, dependent: :destroy
  has_many :ingredients, through: :order_ingredients

  accepts_nested_attributes_for :order_ingredients, allow_destroy: true,
    reject_if: ->(attrs) { attrs[:ingredient_id].blank? }

  validates :estimated_cost, numericality: { greater_than_or_equal_to: 0 }

  scope :recent, -> { order(created_at: :desc) }

  # Transiciones de estado permitidas (avanza un paso a la vez).
  STATUS_FLOW = %w[draft submitted confirmed in_production delivered].freeze

  # Costo estimado = suma del valor agregado (precio de venta) por línea.
  def recalculate_estimated_cost
    self.estimated_cost = order_ingredients.includes(:ingredient).sum do |oi|
      oi.line_value
    end
  end

  def recalculate_estimated_cost!
    recalculate_estimated_cost
    save!
  end

  # draft -> submitted: congela el costo y marca el envío.
  # Solo procede si el pedido es enviable (con líneas y todas en rango).
  def submit!
    return false unless submittable?

    transaction do
      recalculate_estimated_cost
      self.submitted_at = Time.current
      submitted!
    end
    true
  end

  # ¿Puede avanzar al siguiente estado del flujo (sin saltarse pasos)?
  def can_transition_to?(target)
    current = STATUS_FLOW.index(status)
    wanted  = STATUS_FLOW.index(target.to_s)
    return false if current.nil? || wanted.nil?

    wanted == current + 1
  end

  def advance_to!(target)
    return false unless can_transition_to?(target)

    update!(status: target)
  end

  # Siguiente estado del flujo (nil si ya está entregado).
  def next_status
    idx = STATUS_FLOW.index(status)
    STATUS_FLOW[idx + 1] if idx
  end

  def editable?
    draft?
  end

  # ¿Todas las líneas están dentro del rango min/max de su ingrediente?
  def all_lines_in_range?
    order_ingredients.includes(:ingredient).all? do |oi|
      oi.ingredient.qty_in_range?(oi.quantity)
    end
  end

  # Listo para enviar: borrador, con al menos una línea y todas válidas.
  def submittable?
    draft? && order_ingredients.any? && all_lines_in_range?
  end

  # Guarda el pedido como receta personal del cliente (origen custom).
  def to_recipe!(name:)
    transaction do
      recipe = user.recipes.create!(name: name, origin: :custom, is_public: false)
      order_ingredients.includes(:ingredient).each do |oi|
        recipe.recipe_ingredients.create!(ingredient: oi.ingredient, default_qty: oi.quantity)
      end
      recipe
    end
  end
end
