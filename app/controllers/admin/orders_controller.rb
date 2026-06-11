module Admin
  class OrdersController < BaseController
    before_action :set_order, only: %i[show advance]

    # Lista de pedidos, opcionalmente filtrada por estado.
    def index
      @status = params[:status].presence_in(Order.statuses.keys)
      scope = Order.recent.includes(:user, :order_ingredients)
      @orders = @status ? scope.where(status: @status) : scope
      @counts = Order.group(:status).count
    end

    def show; end

    # Avanza el pedido un paso en el flujo de estados.
    def advance
      if @order.advance_to!(params[:status])
        redirect_to admin_order_path(@order), notice: "Pedido actualizado a #{@order.status.humanize}."
      else
        redirect_to admin_order_path(@order), alert: "Transición de estado no permitida."
      end
    end

    private

    def set_order
      @order = Order.find(params[:id])
    end
  end
end
