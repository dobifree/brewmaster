module Admin
  # Panel principal del admin/productor con métricas del negocio.
  class DashboardController < BaseController
    def index
      @orders_by_status = Order.group(:status).count
      @total_orders = Order.count
      @ingredients_count = Ingredient.count
      @public_recipes_count = Recipe.public_catalog.count

      # Ingredientes más usados (por nº de pedidos que los incluyen).
      @top_ingredients = OrderIngredient
        .joins(:ingredient)
        .group("ingredients.name")
        .order(Arel.sql("COUNT(*) DESC"))
        .limit(5)
        .count
    end
  end
end
