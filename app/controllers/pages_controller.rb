# Páginas públicas (landing). No requiere sesión.
class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: :home
  layout "marketing", only: :home

  def home
    # Si ya hay sesión, cada rol va a su espacio.
    if user_signed_in?
      redirect_to(current_admin? ? admin_root_path : dashboard_path) and return
    end

    @featured_recipes = Recipe.public_catalog.order(:name).limit(3).includes(:ingredients)
  end
end
