Rails.application.routes.draw do
  root "dashboard#index"

  get  "/login",  to: "sessions#new"
  post "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy"

  get  "/register", to: "registrations#new"
  post "/register", to: "registrations#create"

  get "dashboard", to: "dashboard#index"
  get "reports", to: "reports#index"
  get "reports/export", to: "reports#export"

  resources :expenses
  resources :incomes
  resources :categories
  resources :accounts
  resources :budgets
  resources :merchants
  resources :tags, except: [:show]
  resources :payment_methods, path: "payment-methods", except: [:show]

  get "/up", to: proc { [200, { "Content-Type" => "text/plain" }, ["OK"]] }

  namespace :api do
    namespace :v1 do
      post "login", to: "sessions#create"
      resources :expenses
      resources :incomes
      resources :categories
      resources :accounts
      resources :budgets
      resources :merchants
      resources :tags
      resources :payment_methods, path: "payment-methods"
      get "summary", to: "reports#summary"
    end
  end
end
