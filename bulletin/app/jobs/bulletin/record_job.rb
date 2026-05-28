# frozen_string_literal: true

module Bulletin
  # Drains a request's normalized warning payload into the store off the request
  # path. Self-contained (inherits ActiveJob::Base, not the host's ApplicationJob)
  # so the engine works regardless of the host's job setup.
  class RecordJob < ::ActiveJob::Base
    queue_as { Bulletin.config.job_queue }

    def perform(payload)
      Bulletin.store.record(payload)
    end
  end
end
