# frozen_string_literal: true

module Bulletin
  module Store
    # No-op backend. Useful in tests and as a kill switch.
    class Null < Base
      def record(_payload); end

      def prune!; end
    end
  end
end
