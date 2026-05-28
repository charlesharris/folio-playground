require "sidekiq/web"

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  mount Sidekiq::Web => "/sidekiq"
  mount Bulletin::Engine => "/bulletin" if defined?(Bulletin::Engine)

  resources :hotels do
    resources :invoices, only: %i[index new create]
  end

  resources :invoices, only: %i[index show edit update destroy] do
    collection { get :overdue }
    resources :payments, only: %i[index new create]
  end

  resources :suppliers

  root "hotels#index"
end
