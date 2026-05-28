# frozen_string_literal: true

module Bulletin
  module Store
    # Interface contract for persistence backends.
    class Base
      # payload is a JSON-safe Hash:
      #   { "controller" =>, "action" =>, "path" =>, "request_id" =>,
      #     "warnings" => [ { "kind", "base_class", "associations", "advice", "backtrace" }, ... ] }
      def record(_payload)
        raise NotImplementedError, "#{self.class} must implement #record"
      end

      # Remove issues/occurrences older than the configured retention window.
      def prune!
        raise NotImplementedError, "#{self.class} must implement #prune!"
      end
    end
  end
end
