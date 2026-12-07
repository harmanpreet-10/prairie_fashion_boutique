Rails.application.routes.draw do
  devise_for :customers, controllers: {
    registrations: "customers/registrations",
    sessions: "customers/sessions"
  }

  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)

  root "products#index"

  resources :products, only: [:index, :show]
  resources :categories, only: [:index, :show]

  resource :account, only: [:show, :update]

  get "about", to: "pages#about", as: :about
  get "contact", to: "pages#contact", as: :contact

  resource :cart, only: [:show] do
    post "add", to: "carts#add"
    patch "update_item", to: "carts#update_item"
    delete "remove", to: "carts#remove"
    delete "clear", to: "carts#clear"
  end

  resources :orders, only: [:index, :new, :create, :show]

  get "checkout", to: "orders#new", as: :checkout

  get "up" => "rails/health#show",
      as: :rails_health_check
end