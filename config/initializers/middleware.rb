require Rails.root.join("app/middleware/idempotency_middleware")
Rails.application.config.middleware.use IdempotencyMiddleware
