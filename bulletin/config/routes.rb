# frozen_string_literal: true

Bulletin::Engine.routes.draw do
  resources :issues, only: %i[index show] do
    member do
      patch :resolve
      patch :mute
      patch :reopen
    end
  end

  root to: "issues#index"
end
