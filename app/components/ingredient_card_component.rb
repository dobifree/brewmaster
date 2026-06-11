# Tarjeta de ingrediente para la paleta "agregar al pedido".
class IngredientCardComponent < ViewComponent::Base
  def initialize(ingredient:, order:, in_order:)
    @ingredient = ingredient
    @order = order
    @in_order = in_order
  end

  def type_label
    { "malt" => "Malta", "hop" => "Lúpulo", "yeast" => "Levadura", "adjunct" => "Adjunto" }
      .fetch(@ingredient.ingredient_type, @ingredient.ingredient_type)
  end

  def range_label
    "#{@ingredient.min_qty.to_i}–#{@ingredient.max_qty.to_i} #{@ingredient.unit}"
  end
end
