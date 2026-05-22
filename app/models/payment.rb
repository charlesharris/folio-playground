class Payment < ApplicationRecord
  PAYMENT_METHODS = %w[ach wire card check].freeze

  belongs_to :invoice

  validates :amount_cents, numericality: { greater_than: 0 }
  validates :payment_method, inclusion: { in: PAYMENT_METHODS }
  validates :paid_at, presence: true

  # after_save :settle_invoice_if_fully_paid
  # use after_commit to ensure transactions are closed before
  #  updating the invoice
  after_commit :settle_invoice_if_fully_paid

  private

  def settle_invoice_if_fully_paid
    invoice.reload
    invoice.update!(status: "paid") if invoice.fully_paid?
  end
end
