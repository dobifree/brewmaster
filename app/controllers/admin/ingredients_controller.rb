module Admin
  class IngredientsController < BaseController
    before_action :set_ingredient, only: %i[edit update destroy]

    def index
      @ingredients = Ingredient.order(:ingredient_type, :name)
    end

    def new
      @ingredient = Ingredient.new(active: true, unit: :g)
    end

    def create
      @ingredient = Ingredient.new(ingredient_params)
      if @ingredient.save
        redirect_to admin_ingredients_path, notice: "Ingrediente creado."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @ingredient.update(ingredient_params)
        redirect_to admin_ingredients_path, notice: "Ingrediente actualizado."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @ingredient.destroy
        redirect_to admin_ingredients_path, notice: "Ingrediente eliminado."
      else
        redirect_to admin_ingredients_path, alert: @ingredient.errors.full_messages.to_sentence
      end
    end

    private

    def set_ingredient
      @ingredient = Ingredient.find(params[:id])
    end

    def ingredient_params
      params.require(:ingredient).permit(
        :name, :description, :ingredient_type, :unit,
        :min_qty, :max_qty, :unit_cost, :added_value, :active
      )
    end
  end
end
