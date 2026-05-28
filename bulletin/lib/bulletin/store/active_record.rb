# frozen_string_literal: true

module Bulletin
  module Store
    # Durable backend: one issue row per fingerprint, with a capped ring of
    # occurrence rows as evidence. Aggregate stats (count, first/last seen)
    # live on the issue so the list view never has to scan occurrences.
    class ActiveRecord < Base
      def record(payload)
        warnings = Array(payload["warnings"])
        return if warnings.empty?

        warnings.each { |warning| record_one(warning, payload) }
      end

      def prune!
        Bulletin::Issue.where(arel_last_seen.lt(Bulletin.config.retention_cutoff)).find_each(&:destroy)
      end

      private

      def arel_last_seen
        Bulletin::Issue.arel_table[:last_seen_at]
      end

      def record_one(warning, context)
        fingerprint = Bulletin::Fingerprint.for(
          kind: warning["kind"],
          base_class: warning["base_class"],
          associations: warning["associations"],
          controller: context["controller"],
          action: context["action"]
        )
        issue = upsert_issue(fingerprint, warning, context)
        append_occurrence(issue, warning, context)
      end

      def upsert_issue(fingerprint, warning, context)
        now   = Time.now
        issue = Bulletin::Issue.find_or_initialize_by(fingerprint: fingerprint)

        issue.kind         ||= warning["kind"]
        issue.base_class   ||= warning["base_class"]
        issue.controller   ||= context["controller"]
        issue.action       ||= context["action"]
        issue.associations   = warning["associations"] if issue.associations.blank?
        issue.advice         = warning["advice"]
        issue.first_seen_at ||= now
        issue.last_seen_at   = now
        issue.occurrence_count = issue.occurrence_count.to_i + 1

        # Regression detection: a resolved issue that recurs is reopened.
        if issue.persisted? && issue.resolved?
          issue.status      = :active
          issue.resolved_at = nil
        end

        issue.save!
        issue
      rescue ::ActiveRecord::RecordNotUnique
        retry # another worker created the issue first; reload and bump it
      end

      def append_occurrence(issue, warning, context)
        issue.occurrences.create!(
          controller: context["controller"],
          action:     context["action"],
          path:       context["path"],
          request_id: context["request_id"],
          backtrace:  warning["backtrace"]
        )
        enforce_cap(issue)
      end

      def enforce_cap(issue)
        cap = Bulletin.config.occurrence_cap
        return unless cap.to_i.positive?

        excess_ids = issue.occurrences.order(created_at: :desc).offset(cap).pluck(:id)
        Bulletin::Occurrence.where(id: excess_ids).delete_all if excess_ids.any?
      end
    end
  end
end
