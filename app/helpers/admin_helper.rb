module AdminHelper
  INGREDIENT_TYPE_LABELS = {
    "malt" => "Malta", "hop" => "Lúpulo", "yeast" => "Levadura", "adjunct" => "Adjunto"
  }.freeze

  UNIT_LABELS = { "g" => "g", "ml" => "ml", "u" => "u" }.freeze

  ORIGIN_LABELS = {
    "fixed" => "Fija (admin)", "custom" => "Personalizada", "ai_generated" => "Generada por IA"
  }.freeze

  STATUS_LABELS = {
    "draft" => "Borrador", "submitted" => "Enviado", "confirmed" => "Confirmado",
    "in_production" => "En producción", "delivered" => "Entregado"
  }.freeze

  def ingredient_type_label(value)
    INGREDIENT_TYPE_LABELS.fetch(value.to_s, value.to_s.humanize)
  end

  def origin_label(value)
    ORIGIN_LABELS.fetch(value.to_s, value.to_s.humanize)
  end

  def status_label(value)
    STATUS_LABELS.fetch(value.to_s, value.to_s.humanize)
  end

  def ingredient_type_options
    INGREDIENT_TYPE_LABELS.map { |value, label| [ label, value ] }
  end

  def unit_options
    UNIT_LABELS.map { |value, label| [ label, value ] }
  end
end
