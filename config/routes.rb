Rails.application.routes.draw do
  devise_for :users

  # Panel del admin/productor
  namespace :admin do
    root "dashboard#index"
    resources :ingredients
    resources :recipes
    resources :orders, only: %i[index show] do
      member { patch :advance }
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Pedidos del cliente (builder con validación en vivo)
  resources :orders, only: %i[index new create show destroy] do
    member do
      patch :submit
      post :save_as_recipe
    end
    resources :order_ingredients, only: %i[create update destroy]
  end

  # Recetas personales del cliente (las públicas viven en /admin/recipes)
  resources :recipes, only: %i[index show destroy]

  # Chat con el maestro cervecero IA
  resources :conversations, only: %i[index show create] do
    resources :messages, only: :create
  end

  # Dashboard del cliente (tras login)
  get "dashboard", to: "dashboard#index"

  # Landing pública
  root "pages#home"
end
