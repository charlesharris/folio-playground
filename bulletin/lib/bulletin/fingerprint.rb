# frozen_string_literal: true

require "digest"

module Bulletin
  # The identity of an "issue". Deliberately built from stable facts only:
  # the kind of problem, the model, the association(s), and the
  # controller#action that triggered it. File/line is intentionally excluded
  # so a refactor doesn't spawn duplicate issues — that detail lives on each
  # occurrence instead.
  module Fingerprint
    module_function

    def for(kind:, base_class:, associations:, controller:, action:)
      raw = [
        kind,
        base_class,
        Array(associations).map(&:to_s).sort.join(","),
        controller,
        action
      ].map(&:to_s).join("|")

      Digest::SHA256.hexdigest(raw)
    end
  end
end
