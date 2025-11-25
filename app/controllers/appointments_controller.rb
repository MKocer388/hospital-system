class AppointmentsController < ApplicationController
  before_action :load_appointment, only: %i[show update destroy]

  # GET /appointments
  #
  # Doktor ve hasta bilgisi ile birlikte JSON döner.
  def index
    appointments = base_scope.order(created_at: :desc)
    render json: serialize_collection(appointments), status: :ok
  end

  # GET /appointments/:id
  def show
    render json: serialize(@appointment), status: :ok
  end

  # POST /appointments
  #
  # {
  #   "appointment": {
  #     "doctor_id": 1,
  #     "patient_id": 2,
  #     "appointment_date": "2025-12-01T09:00:00Z"
  #   }
  # }
  def create
    appointment = Appointment.new(appointment_params)

    if appointment.save
      render json: serialize(appointment),
             status: :created,
             location: appointment
    else
      render json: { errors: appointment.errors.full_messages },
             status: :unprocessable_entity
    end
  end

  # PATCH/PUT /appointments/:id
  def update
    if @appointment.update(appointment_params)
      render json: serialize(@appointment), status: :ok
    else
      render json: { errors: @appointment.errors.full_messages },
             status: :unprocessable_entity
    end
  end

  # DELETE /appointments/:id
  def destroy
    @appointment.destroy!
    head :no_content
  end

  private

  def load_appointment
    @appointment = base_scope.find(params[:id])
  end

  # Eager-load edilmiş temel scope
  def base_scope
    Appointment.includes(:doctor, :patient)
  end

  def appointment_params
    params.require(:appointment).permit(:doctor_id, :patient_id, :appointment_date)
  end

  # Tek kayıt
  def serialize(appointment)
    {
      id: appointment.id,
      appointment_date: appointment.appointment_date,
      doctor: {
        id: appointment.doctor.id,
        name: appointment.doctor.name,
        branch: appointment.doctor.branch,
        is_available: appointment.doctor.is_available
      },
      patient: {
        id: appointment.patient.id,
        name: appointment.patient.name
      }
    }
  end

  # Liste
  def serialize_collection(collection)
    collection.map { |appt| serialize(appt) }
  end
end
