class Hotel < ApplicationRecord
  has_many :invoices, dependent: :restrict_with_error
  has_many :suppliers, -> { distinct }, through: :invoices

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :timezone, presence: true

  before_validation :normalize_code

  scope :by_name, -> { order(:name) }

  def outstanding_balance_cents
    invoices.unpaid.sum("total_cents - COALESCE((SELECT SUM(amount_cents) FROM payments WHERE payments.invoice_id = invoices.id), 0)")
  end

  private

  def normalize_code
    self.code = code.to_s.strip.upcase.presence
  end
end
