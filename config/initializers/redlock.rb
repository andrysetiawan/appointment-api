require "redlock"

redis_url = ENV.fetch("REDIS_URL") { raise "REDIS_URL missing" }

REDLOCK = Redlock::Client.new(
  [ redis_url ],
  retry_count: ENV.fetch("REDLOCK_RETRY_COUNT", 3).to_i,
  retry_delay: ENV.fetch("REDLOCK_RETRY_DELAY", 200).to_i,
  redis_timeout: ENV.fetch("REDLOCK_REDIS_TIMEOUT", 0.1).to_f
)
