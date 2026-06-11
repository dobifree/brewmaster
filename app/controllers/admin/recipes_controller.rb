module Admin
  # Recetas públicas (plantillas del productor): sin dueño, visibles para clientes.
  class RecipesController < BaseController
    before_action :set_recipe, only: %i[edit update destroy]

    def index
      @recipes = Recipe.public_catalog.order(:name).includes(:ingredients)
    end

    def new
      @recipe = Recipe.new(origin: :fixed, is_public: true)
      @recipe.recipe_ingredients.build
    end

    def create
      @recipe = Recipe.new(recipe_params)
      @recipe.user = nil # plantilla del admin
      if @recipe.save
        redirect_to admin_recipes_path, notice: "Receta creada."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @recipe.update(recipe_params)
        redirect_to admin_recipes_path, notice: "Receta actualizada."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @recipe.destroy
      redirect_to admin_recipes_path, notice: "Receta eliminada."
    end

    private

    def set_recipe
      @recipe = Recipe.public_catalog.find(params[:id])
    end

    def recipe_params
      params.require(:recipe).permit(
        :name, :style, :origin, :is_public,
        recipe_ingredients_attributes: %i[id ingredient_id default_qty _destroy]
      )
    end
  end
end
