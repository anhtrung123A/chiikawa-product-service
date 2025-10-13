Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :products do
        collection do
          post :import
          get  :search
        end
      end
    end
  end
end
