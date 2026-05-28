# frozen_string_literal: true

module Bulletin
  # One row per fingerprint — the triage unit. Holds Bullet's own fix advice
  # plus aggregate stats, so the list view is a single cheap query.
  class Issue < ApplicationRecord
    self.table_name = "bulletin_issues"

    has_many :occurrences,
             class_name: "Bulletin::Occurrence",
             foreign_key: :bulletin_issue_id,
             inverse_of: :issue,
             dependent: :delete_all

    enum :status, { active: 0, resolved: 1, muted: 2 }

    serialize :associations, coder: JSON, type: Array

    validates :fingerprint, presence: true, uniqueness: true

    scope :recent, -> { order(last_seen_at: :desc) }

    def association_label
      Array(associations).join(", ")
    end

    def label
      [base_class, association_label].reject(&:blank?).join(" → ")
    end

    def endpoint
      [controller, action].compact.join("#")
    end

    def resolve!
      update!(status: :resolved, resolved_at: Time.now)
    end

    def reopen!
      update!(status: :active, resolved_at: nil)
    end

    def mute!(until_time = nil)
      update!(status: :muted, muted_until: until_time)
    end
  end
end
