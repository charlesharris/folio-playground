class MarkInvoicesOverdueJob < ApplicationJob
  queue_as :default

  def perform
    scope = Invoice.where(status: %w[sent draft]).where("due_date < ?", Date.current)
    updated = scope.update_all(status: "overdue", updated_at: Time.current)
    Rails.logger.info "[MarkInvoicesOverdueJob] flipped #{updated} invoices to overdue"
    updated
  end
end
