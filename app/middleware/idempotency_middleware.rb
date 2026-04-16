class IdempotencyMiddleware
  IDEMPOTENT_PATHS = Rails.application.config.endpoint_protected || []

  def initialize(app)
    @app = app
  end

  def call(env)
    request = Rack::Request.new(env)

    unless IDEMPOTENT_PATHS.any? { |p| request.path.start_with?(p) } &&
           (request.post? || request.put?)
      return @app.call(env)
    end

    key = request.get_header("HTTP_IDEMPOTENCY_KEY")

    unless key
      return [
        400,
        { "Content-Type" => "application/json" },
        [ { error: "Idempotency-Key header required" }.to_json ]
      ]
    end

    cache_key = "idempotency:#{key}"

    cached = Rails.cache.read(cache_key)

    if cached
      Rails.logger.info("Returning cached response for idempotency key #{key}")
      return cached
    end

    status, headers, response = @app.call(env)

    if status.between?(200, 299)
      body = +""
      response.each { |chunk| body << chunk }

      result = [ status, headers, [ body ] ]

      Rails.cache.write(cache_key, result, expires_in: 24.hours)

      return result
    end

    [ status, headers, response ]
  end
end
