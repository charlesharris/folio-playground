# frozen_string_literal: true

module Bulletin
  # A single recorded instance of an issue — the evidence (where/when/stack).
  # Capped per issue by Store::ActiveRecord so a hammered endpoint can't flood
  # the table.
  class Occurrence < ApplicationRecord
    self.table_name = "bulletin_occurrences"

    belongs_to :issue,
               class_name: "Bulletin::Issue",
               foreign_key: :bulletin_issue_id,
               inverse_of: :occurrences

    serialize :backtrace, coder: JSON, type: Array

    def endpoint
      [controller, action].compact.join("#")
    end
  end
end
