require "rails_helper"

RSpec.describe "Autenticación y acceso por rol", type: :request do
  describe "landing pública" do
    it "muestra la landing a un visitante sin sesión" do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("maestro cervecero IA")
    end
  end

  describe "rutas protegidas" do
    it "redirige al login a un visitante sin sesión" do
      get dashboard_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "panel admin" do
    it "deja entrar a un admin" do
      sign_in create(:user, :admin)
      get admin_root_path
      expect(response).to have_http_status(:ok)
    end

    it "rechaza a un cliente y lo manda a su dashboard con alerta" do
      sign_in create(:user)
      get admin_root_path
      expect(response).to redirect_to(dashboard_path)
      follow_redirect!
      expect(response.body).to include("No tienes acceso")
    end
  end

  describe "aterrizaje tras login" do
    it "muestra el dashboard del cliente en /dashboard" do
      sign_in create(:user)
      get dashboard_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Tu cervecería personal")
    end

    it "un cliente con sesión que visita la landing es enviado a su dashboard" do
      sign_in create(:user)
      get root_path
      expect(response).to redirect_to(dashboard_path)
    end

    it "un admin que visita la landing es enviado al panel admin" do
      sign_in create(:user, :admin)
      get root_path
      expect(response).to redirect_to(admin_root_path)
    end
  end
end
