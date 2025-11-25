Rails.application.routes.draw do
  # Doktorlar
  resources :doctors, only: [:index] do
    collection do
      get :available   # /doctors/available
    end
  end

  # Hastalar
  resources :patients, only: [:index, :create]

  # Randevular
  resources :appointments, only: [:index, :create, :destroy]
end
