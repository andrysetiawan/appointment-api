class Appointment
  include Mongoid::Document
  include Mongoid::Timestamps

  field :doctor_id, type: String
  field :patient_id, type: String
  field :start_time, type: Time
  field :end_time, type: Time

  index({ doctor_id: 1, start_time: 1, end_time: 1 }, { unique: true })

  validates :doctor_id, :patient_id, :start_time, :end_time, presence: true
  validate :end_must_be_greater_than_start
  validate :no_overlapping_appointment_on_create, on: :create

  def end_must_be_greater_than_start
    return if start_time.blank? || end_time.blank?

    if end_time <= start_time
      errors.add(:end_time, "must be greater than Start Time")
    end
  end

  def no_overlapping_appointment_on_create
    return if doctor_id.blank? || start_time.blank? || end_time.blank?

    if Appointment.where(doctor_id: doctor_id)
                  .where(:start_time.lt => end_time, :end_time.gt => start_time).exists?
      errors.add(:base, "Doctor is not available during the requested time slot")
    end
  end
end
