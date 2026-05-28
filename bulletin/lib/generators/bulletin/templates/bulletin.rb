# frozen_string_literal: true

Bulletin.configure do |config|
  # Persistence backend. :active_record is the only durable backend today;
  # :null disables recording. (:redis / :hybrid are planned.)
  # config.store = :active_record

  # How warnings are written. :active_job keeps recording off the request path
  # (recommended); :inline writes synchronously (handy in development with no
  # worker running).
  # config.write_strategy = :active_job

  # ActiveJob queue used when write_strategy is :active_job.
  # config.job_queue = :bulletin

  # Max occurrence rows kept per issue (older ones are pruned).
  # config.occurrence_cap = 50

  # How long issues are retained; PruneJob deletes anything older.
  # config.retention = 7.days

  # Whether to record. Defaults to Bullet.enable? (dev/staging only).
  # config.enabled = Rails.env.local?

  # Authorize access to the mounted UI (Sidekiq::Web / Flipper style).
  # Returns truthy to allow. Defaults to development-only when nil.
  # config.authenticate_with = ->(request) { request.session[:admin] }
end
