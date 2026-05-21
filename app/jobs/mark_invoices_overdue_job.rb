class MarkInvoicesOverdueJob < ApplicationJob
  queue_as :default

  def perform
    scope = Invoice.where(status: %w[sent draft]).where("due_date < ?", Date.current)
    count = 0
    scope.each do |invoice|
      invoice.update!(status: "overdue")
      count += 1
    end
    Rails.logger.info "[MarkInvoicesOverdueJob] flipped #{count} invoices to overdue"
    count
  end
end
