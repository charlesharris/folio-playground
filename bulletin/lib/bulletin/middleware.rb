# frozen_string_literal: true

module Bulletin
  # Inserted *after* Bullet::Rack (i.e. inside it), so on the response unwind we
  # run before Bullet's own `ensure` nulls the thread-local collector. We read
  # the already-deduped notifications, attach request context from the env
  # (Bullet never populates notification.path), and hand a JSON-safe payload to
  # the store. Persistence failures are swallowed — Bulletin must never break a
  # host request.
  class Middleware
    def initialize(app)
      @app = app
    end

    def call(env)
      status, headers, body = @app.call(env)

      begin
        persist(env) if recordable?
      rescue StandardError => e
        Bulletin.logger&.error("[Bulletin] failed to record warnings: #{e.class}: #{e.message}")
      end

      [status, headers, body]
    end

    private

    def recordable?
      Bulletin.config.enabled? &&
        defined?(Bullet) && Bullet.enable? && Bullet.start?
    end

    def persist(env)
      # Force unused-eager-loading detection to finalize; it isn't added to the
      # collection until notification? runs (Bullet does this just after us, but
      # we'd miss it otherwise). Re-running is harmless — the collector is a Set.
      Bullet.notification?

      collector = Bullet.notification_collector
      collection = collector && collector.collection
      return if collection.nil? || collection.empty?

      warnings = collection.map { |notification| Bulletin::Warning.from(notification) }
      Bulletin.dispatch(request_context(env).merge("warnings" => warnings))
    end

    def request_context(env)
      params = env["action_dispatch.request.path_parameters"] || {}
      {
        "controller" => params[:controller],
        "action"     => params[:action],
        "path"       => env["PATH_INFO"],
        "request_id" => env["action_dispatch.request_id"]
      }
    end
  end
end
