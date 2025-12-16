Rails.application.routes.draw do

  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'

  devise_for :users,
             controllers: {
               sessions: 'users/sessions',
               registrations: 'users/registrations'
             },
             defaults: { format: :json }

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :webhooks do
    match "meta/receive", to: "meta#receive", via: [ :get, :post ]
  end

  namespace :api do
    namespace :v1 do
      resources :stores
      resources :customers
      resources :conversations do
        resources :messages, only: [:index, :create]
      end

      namespace :whatsapp do
        resources :business_accounts
        resources :phone_numbers, only: [:index, :show] do
          collection do
            post :sync
          end
        end
        resources :templates do
          collection do
            post :sync
          end
        end
        resources :flows do
          collection do
            post :sync
          end
          member do
            post :publish
            post :deprecate
          end
        end
      end
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
