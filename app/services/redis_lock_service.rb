class RedisLockService
  DEFAULT_TTL = 2000 # milliseconds

  class LockAcquisitionError < StandardError; end

  def self.with_lock(key, ttl: DEFAULT_TTL)
    lock_info = REDLOCK.lock(key, ttl)

    raise LockAcquisitionError, "Resource is locked: #{key}" unless lock_info

    begin
      yield
    ensure
      REDLOCK.unlock(lock_info)
    end
  end
end
