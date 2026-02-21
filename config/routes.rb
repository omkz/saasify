Rails.application.routes.draw do
  # Authentication
  resource :registration, only: [:new, :create]
  resource :session
  resources :password_resets, only: [:new, :create, :edit, :update], param: :token

  # Multi-tenancy
  resources :account_switches, only: [:create]
  resources :accounts, only: [:new, :create, :show] do
    resources :invitations, only: [:new, :create]
  end
  get "/invitations/:token", to: "invitations#show", as: :accept_invitation
  post "/invitations/:token", to: "invitations#accept", as: :confirm_invitation

  # Onboarding
  resource :onboarding, only: [:show, :update]
  resource :confirmation, only: [:show, :new, :create]

  # Admin
  namespace :admin do
    resource :dashboard, only: [:show]
    resources :users, only: [:index, :show]
    resources :accounts, only: [:index, :show]
    root to: "dashboards#show"
  end

  # Settings
  resource :settings, only: [:show]
  resource :profile, only: [:update]

  # Dashboard
  get "dashboards/show"
  root "dashboards#show"

  # Billing
  resources :plans, only: [:index]
  resources :checkouts, only: [:create] do
    collection do
      get :success
      get :cancel
    end
  end
  resource :billing_portal, only: [:create]
  post "/webhooks/stripe", to: "webhooks#create", as: :stripe_webhook

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
