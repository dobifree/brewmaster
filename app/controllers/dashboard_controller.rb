# Aterrizaje del cliente final tras iniciar sesión.
class DashboardController < ApplicationController
  def index
    redirect_to admin_root_path if current_admin?
  end
end
