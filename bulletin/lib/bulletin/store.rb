# frozen_string_literal: true

module Bulletin
  # The single write boundary. Every backend (today: ActiveRecord/Null; later:
  # Redis/hybrid) implements the same interface, so the middleware, jobs, and
  # UI never need to know how warnings are stored.
  module Store
    BACKENDS = {
      active_record: "Bulletin::Store::ActiveRecord",
      null: "Bulletin::Store::Null"
    }.freeze

    module_function

    def build(name)
      class_name = BACKENDS.fetch(name.to_sym) do
        raise ArgumentError, "Unknown Bulletin store: #{name.inspect} (expected one of #{BACKENDS.keys})"
      end
      Object.const_get(class_name).new
    end
  end
end
