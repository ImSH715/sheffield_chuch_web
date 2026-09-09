Rails.application.routes.draw do
  devise_for :users

  root "dashboard#index"

  get "dashboard", to: "dashboard#index"
  get "bible", to: "bible#index"
  post "bible/record_reading", to: "bible#record_reading", as: :record_bible_reading
  get "bible/statistics", to: "bible#statistics", as: :bible_statistics
  get "profile", to: "profile#index"

  resources :notices
  resources :groups, only: [:index, :show] do
    resources :prayer_requests, only: [:index, :new, :create, :destroy]
  end
  resources :tasks, only: [:index] do
    member do
      patch :complete
    end
  end
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :admin do
    root "dashboard#index"

    resources :tasks, except: :show
    resources :users do
      member do
        patch :approve
        patch :reject
        patch :set_role
      end
    end
    resources :groups, except: :show
    resources :notices, except: :show
  end
end
