class DoctorsController < ApplicationController
  before_action :load_doctor, only: %i[show update destroy]

  # GET /doctors
  #
  # /doctors?available=true   → sadece uygun doktorlar
  # /doctors?available=false  → tüm doktorlar
  # /doctors                  → tüm doktorlar
  def index
    doctors = doctors_scope
    render json: doctors, status: :ok
  end

  # GET /doctors/:id
  def show
    render json: @doctor, status: :ok
  end

  # POST /doctors
  #
  # {
  #   "doctor": {
  #     "name": "Ahmet Demir",
  #     "branch": "Cardiology",
  #     "is_available": true
  #   }
  # }
  def create
    doctor = Doctor.new(doctor_params)

    if doctor.save
      render json: doctor, status: :created, location: doctor
    else
      render json: { errors: doctor.errors.full_messages },
             status: :unprocessable_entity
    end
  end

  # PATCH/PUT /doctors/:id
  def update
    if @doctor.update(doctor_params)
      render json: @doctor, status: :ok
    else
      render json: { errors: @doctor.errors.full_messages },
             status: :unprocessable_entity
    end
  end

  # DELETE /doctors/:id
  def destroy
    @doctor.destroy!
    head :no_content
  end

  private

  def load_doctor
    @doctor = Doctor.find(params[:id])
  end

  # available parametresini boolean’a çevirerek scope seçiyoruz
  def doctors_scope
    available = params[:available]
    bool = ActiveModel::Type::Boolean.new.cast(available)
    return Doctor.available if bool

    Doctor.all
  end

  def doctor_params
    params.require(:doctor).permit(:name, :branch, :is_available)
  end
end
