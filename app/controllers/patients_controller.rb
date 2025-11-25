class PatientsController < ApplicationController
  before_action :load_patient, only: %i[show update destroy]

  # GET /patients
  def index
    patients = Patient.order(:name)
    render json: patients, status: :ok
  end

  # GET /patients/:id
  def show
    render json: @patient, status: :ok
  end

  # POST /patients
  #
  # Şu iki formu da kabul eder:
  # { "name": "Nurettin Şenyer" }
  # { "patient": { "name": "Nurettin Şenyer" } }
  def create
    name = normalized_name

    if name.blank?
      return render json: { error: "name parametresi zorunlu" },
                    status: :unprocessable_entity
    end

    patient = Patient.find_or_create_by!(name: name)

    render json: patient, status: :created
  end

  # PATCH/PUT /patients/:id
  def update
    if @patient.update(patient_params)
      render json: @patient, status: :ok
    else
      render json: { errors: @patient.errors.full_messages },
             status: :unprocessable_entity
    end
  end

  # DELETE /patients/:id
  def destroy
    @patient.destroy!
    head :no_content
  end

  private

  def load_patient
    @patient = Patient.find(params[:id])
  end

  def normalized_name
    raw = params[:name] || params.dig(:patient, :name)
    raw.is_a?(String) ? raw.strip : raw
  end

  def patient_params
    params.require(:patient).permit(:name)
  end
end
