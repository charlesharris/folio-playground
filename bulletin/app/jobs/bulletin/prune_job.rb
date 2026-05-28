# frozen_string_literal: true

module Bulletin
  # Enqueue periodically (e.g. from cron / a recurring job) to age out issues
  # past the configured retention window.
  class PruneJob < ::ActiveJob::Base
    queue_as { Bulletin.config.job_queue }

    def perform
      Bulletin.store.prune!
    end
  end
end
