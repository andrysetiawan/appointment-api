class Api::V1::BaseController < ApplicationController
  rescue_from Errors::ServiceError, with: :handle_service_error
  rescue_from Mongoid::Errors::Validations, with: :handle_mongo_validation
  rescue_from StandardError, with: :handle_internal_error

  private
  def handle_mongo_validation(exception)
    render json: {
      error: "Validation failed",
      details: exception.document.errors.full_messages
    }, status: :unprocessable_entity
  end

  def handle_service_error(exception)
    status = case exception
    when Errors::TimeRangeError, Errors::InvalidParamsError then :unprocessable_entity
    when Errors::OverlapError then :conflict
    when Errors::LockBusyError then :too_many_requests
    when Errors::NotFoundError then :not_found
    else :internal_server_error
    end
    render json: { error: exception.message }, status: status
  end

  def handle_internal_error(exception)
    Rails.logger.error("#{exception.class} - #{exception.message}")
    Rails.logger.error(exception.backtrace.join("\n")) if Rails.env.development?
    render json: { error: "Internal server error" }, status: :internal_server_error
  end
end
