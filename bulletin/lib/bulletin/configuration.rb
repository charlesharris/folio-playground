# frozen_string_literal: true

module Bulletin
  # Host-facing configuration. Sensible dev-first defaults; the seams that
  # matter for a future production story (store backend, write strategy) are
  # decoupled so they can evolve independently.
  class Configuration
    attr_accessor :write_strategy, :job_queue, :occurrence_cap, :authenticate_with
    attr_reader :store, :retention

    def initialize
      @store            = :active_record # :active_record | :null  (seam for :redis/:hybrid)
      @write_strategy   = :active_job    # :active_job | :inline
      @job_queue        = :bulletin
      @retention        = 7 * 24 * 60 * 60 # seconds; coerced from Durations too
      @occurrence_cap   = 50               # max occurrence rows kept per issue
      @enabled          = nil              # nil => follow Bullet.enable?
      @authenticate_with = nil             # ->(request) { ... } ; nil => dev-only access
    end

    def store=(name)
      @store = name.to_sym
      Bulletin.reset_store!
      @store
    end

    def retention=(value)
      # Accept ActiveSupport::Duration (7.days) or a raw seconds Numeric.
      @retention = value.respond_to?(:to_i) ? value.to_i : value
    end

    def retention_cutoff
      Time.now - retention
    end

    # Whether Bulletin should record at all. Defaults to Bullet's own switch so
    # it inherits Bullet's dev/staging-only posture unless explicitly overridden.
    def enabled?
      return defined?(Bullet) && Bullet.enable? if @enabled.nil?

      @enabled.respond_to?(:call) ? !!@enabled.call : !!@enabled
    end

    def enabled=(value)
      @enabled = value
    end
  end
end
