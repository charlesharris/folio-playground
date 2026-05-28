# frozen_string_literal: true

# Bulletin is only loaded in development (see Gemfile), so guard the config.
if defined?(Bulletin)
  Bulletin.configure do |config|
    # Write synchronously so warnings appear without a running Sidekiq worker.
    config.write_strategy = :inline
  end
end
