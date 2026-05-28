# frozen_string_literal: true

require "bulletin/version"
require "bulletin/configuration"
require "bulletin/fingerprint"
require "bulletin/warning"
require "bulletin/store"
require "bulletin/store/base"
require "bulletin/store/null"
require "bulletin/store/active_record"
require "bulletin/middleware"
require "bulletin/engine" if defined?(::Rails::Engine)

# Bulletin gives Bullet a memory. Bullet detects N+1 / unused-eager-loading /
# counter-cache problems per request but forgets them immediately; Bulletin
# reads Bullet's per-request findings, fingerprints them into durable "issues"
# (Sentry-style), and exposes a mountable UI for triage.
module Bulletin
  class << self
    def config
      @config ||= Configuration.new
    end

    def configure
      yield config
    end

    # The active persistence backend (memoized). Reset when the store changes.
    def store
      @store ||= Store.build(config.store)
    end

    def reset_store!
      @store = nil
    end

    # Routes a normalized payload to the store, inline or via ActiveJob,
    # depending on the configured write strategy.
    def dispatch(payload)
      case config.write_strategy
      when :active_job
        RecordJob.perform_later(payload)
      else # :inline
        store.record(payload)
      end
    end

    def logger
      return Rails.logger if defined?(Rails) && Rails.respond_to?(:logger)

      nil
    end
  end
end
