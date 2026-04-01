Rails.application.routes.draw do
  get "sign_up", to: "registrations#new"
  post "sign_up", to: "registrations#create"
  get "sign_in", to: "sessions#new"
  post "sign_in", to: "sessions#create"
  delete "sign_out", to: "sessions#destroy"

  resources :days, only: [:index, :show, :new, :create]
  resource :wheel, only: [:show], controller: "wheel"
  resources :observations, only: [:index] do
    collection do
      post :generate_patterns
    end
  end

  root "dashboard#show"

  get "up" => "rails/health#show", as: :rails_health_check
end
