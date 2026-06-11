class OrderIngredientsController < ApplicationController
  before_action :set_order
  before_action :ensure_editable
  before_action :set_line, only: %i[update destroy]

  def create
    @order_ingredient = @order.order_ingredients.new(create_params)
    @saved = @order_ingredient.save
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @order }
    end
  end

  # Validación min/max en vivo: si la cantidad cae fuera de rango, el modelo
  # rechaza el guardado y la línea se re-renderiza en rojo con el valor ingresado.
  def update
    @order_ingredient.assign_attributes(update_params)
    @saved = @order_ingredient.save
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @order }
    end
  end

  def destroy
    @ingredient = @order_ingredient.ingredient
    @order_ingredient.destroy
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @order }
    end
  end

  private

  def set_order
    @order = current_user.orders.find(params[:order_id])
  end

  def set_line
    @order_ingredient = @order.order_ingredients.find(params[:id])
  end

  def ensure_editable
    redirect_to @order, alert: "Este pedido ya no se puede editar." unless @order.editable?
  end

  def create_params
    params.require(:order_ingredient).permit(:ingredient_id, :quantity)
  end

  def update_params
    params.require(:order_ingredient).permit(:quantity)
  end
end
