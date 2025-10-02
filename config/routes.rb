# Rails.application.routes.draw do
#   # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

#   # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
#   # Can be used by load balancers and uptime monitors to verify that the app is live.
#   get "up" => "rails/health#show", as: :rails_health_check

#   # Defines the root path route ("/")
#   # root "posts#index"
# end

Rails.application.routes.draw do
  # CSRF токен
  get '/csrf_token', to: 'application#csrf_token'
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  # API routes
  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :patients, only: [:index, :show, :create, :update, :destroy]
      resources :doctors, only: [:index, :show, :create, :update, :destroy] do
        post 'add_patients', on: :member
      end
    end
  end

  # RESTful routes for the web application (if any)
end
