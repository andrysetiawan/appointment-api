require "test_helper"

class Api::V1::AppointmentsControllerTest < ActionDispatch::IntegrationTest
  def setup
    # Ensure a clean Mongoid state without relying on AR fixtures
    Appointment.delete_all

    @base_params = {
      doctor_id: "D123",
      patient_id: "P456",
      start_time: "2026-02-10T12:00:00+07:00",
      end_time: "2026-02-10T13:30:00+07:00"
    }
  end

  test "doctor must not have overlapping appointments" do
    post api_v1_appointments_url, params: { appointment: @base_params }
    assert_response :created

    post api_v1_appointments_url, params: { appointment: @base_params.merge(start_time: "2026-02-10T13:00:00+07:00", end_time: "2026-02-10T14:00:00+07:00") }
    assert_response :conflict

    body = JSON.parse(response.body)
    assert_equal "Doctor already has an appointment in this time range", body["error"]
  end

  test "endpoint returns lock busy on concurrent creation attempts" do
    original_with_lock = RedisLockService.method(:with_lock)

    RedisLockService.define_singleton_method(:with_lock) do |*args, **kwargs|
      raise RedisLockService::LockAcquisitionError, "Resource is locked"
    end

    begin
      post api_v1_appointments_url, params: { appointment: @base_params }
      assert_response :too_many_requests

      body = JSON.parse(response.body)
      assert_equal "Slot is currently being booked. Please try again.", body["error"]
    ensure
      RedisLockService.define_singleton_method(:with_lock, original_with_lock)
    end
  end
end
