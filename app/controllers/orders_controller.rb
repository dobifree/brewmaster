class OrdersController < ApplicationController
  before_action :set_order, only: %i[show submit destroy save_as_recipe]

  def index
    @orders = current_user.orders.recent.includes(:order_ingredients)
  end

  # Selección de modo: desde cero o a partir de una receta pública.
  def new
    @public_recipes = Recipe.public_catalog.order(:name).includes(:ingredients)
  end

  def create
    @order = current_user.orders.new(status: :draft)
    recipe = find_public_recipe(params.dig(:order, :recipe_id))

    @order.recipe = recipe if recipe
    @order.save!
    copy_recipe_ingredients(recipe, @order) if recipe

    redirect_to @order, notice: "Pedido creado. Ajusta tus ingredientes y envíalo."
  end

  # Builder del pedido (validación min/max en vivo vía Turbo Streams).
  def show
    @available_ingredients = Ingredient.active.order(:ingredient_type, :name)
    @used_ingredient_ids = @order.order_ingredients.pluck(:ingredient_id).to_set
  end

  def submit
    if @order.submit!
      NotifyAdminNewOrderJob.perform_later(@order.id)
      redirect_to @order, notice: "¡Pedido enviado! Te avisaremos del avance."
    else
      redirect_to @order, alert: "No se pudo enviar: revisa que todas las cantidades estén en rango."
    end
  end

  def destroy
    @order.destroy
    redirect_to orders_path, notice: "Pedido eliminado."
  end

  # Guarda el pedido actual como receta personal del cliente.
  def save_as_recipe
    if @order.order_ingredients.empty?
      redirect_to(@order, alert: "Agrega ingredientes antes de guardar la receta.") and return
    end

    name = params[:name].presence || "Mi receta #{Date.current}"
    recipe = @order.to_recipe!(name: name)
    redirect_to recipe_path(recipe), notice: "Receta guardada en tu colección."
  end

  private

  def set_order
    @order = current_user.orders.find(params[:id])
  end

  def find_public_recipe(id)
    id.present? ? Recipe.public_catalog.find_by(id: id) : nil
  end

  # Copia los ingredientes de una receta base al pedido, ajustando al rango válido.
  def copy_recipe_ingredients(recipe, order)
    recipe.recipe_ingredients.includes(:ingredient).each do |ri|
      qty = ri.default_qty.clamp(ri.ingredient.min_qty, ri.ingredient.max_qty)
      order.order_ingredients.create!(ingredient: ri.ingredient, quantity: qty)
    end
  end
end
