class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  # Toda la app requiere sesión salvo donde se indique lo contrario.
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  # Las páginas de Devise usan un layout propio (oscuro, centrado).
  layout :layout_for_request

  helper_method :current_admin?

  private

  def current_admin?
    user_signed_in? && current_user.admin?
  end

  # Acceso solo para admin/productor.
  def authenticate_admin!
    authenticate_user!
    return if current_user.admin?

    redirect_to dashboard_path, alert: "No tienes acceso a esa sección."
  end

  # Tras login, cada rol aterriza en su espacio.
  def after_sign_in_path_for(resource)
    resource.admin? ? admin_root_path : dashboard_path
  end

  def layout_for_request
    devise_controller? ? "auth" : "application"
  end

  # Permitir nombre en registro/edición de perfil.
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :name ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :name ])
  end
end
