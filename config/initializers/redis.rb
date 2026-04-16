require "redis"
require "connection_pool"

redis_url = ENV.fetch("REDIS_URL") { raise "REDIS_URL missing" }

REDIS = ConnectionPool.new(
  size: ENV.fetch("REDIS_POOL_SIZE", 5).to_i,
  timeout: ENV.fetch("REDIS_POOL_TIMEOUT", 5).to_i
) do
  Redis.new(
    url: redis_url,
    reconnect_attempts: 3,
    timeout: 2.0
  )
end

module AppRedis
  def self.with(&block)
    REDIS.with(&block)
  end
end
