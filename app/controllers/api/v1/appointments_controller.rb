class Api::V1::AppointmentsController < Api::V1::BaseController
  rescue_from Appointments::CreateService::ServiceError, with: :handle_service_error
  rescue_from Mongoid::Errors::Validations, with: :handle_mongo_validation
  def create
    appointment = Appointments::CreateService.new(appointment_params).call
    render json: appointment, status: :created
  end

  private

  def appointment_params
    params.require(:appointment).permit(:doctor_id, :patient_id, :start_time, :end_time)
  end
end
