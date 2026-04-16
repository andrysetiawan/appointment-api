class Rack::Attack
  RACK_ATTACK_PATHS = Rails.application.config.endpoint_protected || []
  Rack::Attack.cache.store = ActiveSupport::Cache::RedisCacheStore.new(
    url: ENV["REDIS_URL"]
  )

  def self.protected_path?(req)
    RACK_ATTACK_PATHS.any? do |path|
      req.path.start_with?(path)
    end
  end

  # Throttle by IP (e.g. 5 requests per minute)
  throttle("req/ip", limit: 5, period: 1.minute) do |req|
    req.ip if protected_path?(req) && req.post?
  end

  # Custom response
  self.throttled_response = lambda do |env|
    match_data = env["rack.attack.match_data"] || {}
    retry_after = match_data[:period]

    [
      429,
      {
        "Content-Type" => "application/json",
        "Retry-After" => retry_after.to_s
      },
      [
        {
          error: "Rate limit exceeded. Try again later."
        }.to_json
      ]
    ]
  end
end
