module Admin
  # Controlador base del panel admin: exige rol admin en todas las acciones.
  class BaseController < ApplicationController
    before_action :authenticate_admin!

    layout "admin"
  end
end
