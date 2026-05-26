class Hotel < ApplicationRecord
  has_many :invoices, dependent: :restrict_with_error
  has_many :suppliers, -> { distinct }, through: :invoices

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :timezone, presence: true

  before_validation :normalize_code

  scope :by_name, -> { order(:name) }

  # still multiple queries, but much better.  Could bypass loading AR objects into
  # memory by using pluck...sum, but maybe premature.  Further optimizations possible
  # depending on what usage of this data looks like.
  def outstanding_balance_cents
    total_unpaid_invoices_amount_cents = invoices.unpaid.sum(:total_cents)
    unpaid_invoices_payments_amount_cents = invoices.unpaid.joins(:payments).sum('payments.amount_cents')

    total_unpaid_invoices_amount_cents - unpaid_invoices_payments_amount_cents
  end

  # Original code with a n+1 loop loading each payment on an unpaid invoice
  def outstanding_balance_cents_old
    total = 0
    invoices.unpaid.each do |invoice|
      paid = invoice.payments.sum(:amount_cents)
      total += invoice.total_cents - paid
    end
    total
  end

  private

  def normalize_code
    self.code = code.to_s.strip.upcase.presence
  end
end
