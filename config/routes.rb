Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Public routes (no authentication required) - no path prefix
  scope module: :public do
    resources :documents, only: [:index, :show] do
      resources :comments, only: [:index, :create, :destroy]
      resources :likes, only: [:create, :destroy]
    end

    resources :blocks, only: [:show] do
      resources :comments, only: [:index, :create, :destroy]
      resources :likes, only: [:create, :destroy]
    end
  end

  # Authenticated routes (requires login + Pundit authorization) - /auth prefix
  namespace :authenticated, path: 'auth' do
    resources :documents do
      member do
        post :publish
        post :unpublish
      end
    end

    resources :blocks

    # Moderation: only for moderators/admins
    resources :comments, only: [:destroy]
  end

  # Defines the root path route ("/")
  root "public/documents#index"
end
