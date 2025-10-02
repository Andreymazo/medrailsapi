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
      # post 'bmi_calculator/calculate', to: 'bmi_calculator#calculate'
      resources :patients, only: [:index, :show, :create, :update, :destroy]
      resources :doctors, only: [:index, :show, :create, :update, :destroy] do
        post 'add_patients', on: :member
      end
       # Добавляем новый маршрут для расчета BMI
      get 'bmi_calculator/calculate_bmi', to: 'bmi_calculator#calculate_bmi'
      post 'bmr_calculator/calculate', to: 'bmr_calculator#calculate_bmr'
      get 'bmr_history', to: 'bmr_history#index'


    end
  end

  # RESTful routes for the web application (if any)
end
