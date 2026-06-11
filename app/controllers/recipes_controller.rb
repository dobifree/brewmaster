# Recetas personales del cliente (las públicas del admin viven en Admin::RecipesController).
class RecipesController < ApplicationController
  before_action :set_recipe, only: %i[show destroy]

  def index
    @recipes = current_user.recipes.order(created_at: :desc).includes(:ingredients)
  end

  def show; end

  def destroy
    @recipe.destroy
    redirect_to recipes_path, notice: "Receta eliminada."
  end

  private

  def set_recipe
    @recipe = current_user.recipes.find(params[:id])
  end
end
