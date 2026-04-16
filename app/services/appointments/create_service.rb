
class Appointments::CreateService
  include Errors

  def initialize(params)
    @doctor_id = params[:doctor_id]
    @patient_id = params[:patient_id]
    @start_time = parse_time(params[:start_time])
    @end_time = parse_time(params[:end_time])
  end

  def call
    validate_time_range!

    RedisLockService.with_lock(lock_key) do
      check_overlap!
      create_appointment!
    end
  rescue RedisLockService::LockAcquisitionError
    raise Errors::LockBusyError, "Slot is currently being booked. Please try again."
  end

  private

  attr_reader :doctor_id, :patient_id, :start_time, :end_time

  def parse_time(value)
    return nil if value.blank?
    Time.zone.parse(value) rescue nil
  end

  def lock_key
    "lock:doctor:#{doctor_id}:#{start_time.to_i}"
  end

  def validate_time_range!
    return if start_time.blank? || end_time.blank?

    if end_time <= start_time
      raise Errors::TimeRangeError, "End time must be greater than start time"
    end
  end

  def check_overlap!
    if Appointment.where(
      doctor_id: doctor_id,
      :start_time.lt => end_time,
      :end_time.gt => start_time
    ).exists?
      raise Errors::OverlapError, "Doctor already has an appointment in this time range"
    end
  end

  def create_appointment!
    Appointment.create!(
      doctor_id: doctor_id,
      patient_id: patient_id,
      start_time: start_time,
      end_time: end_time
    )
  end
end
