class Hotel < ApplicationRecord
  has_many :invoices, dependent: :restrict_with_error
  has_many :suppliers, -> { distinct }, through: :invoices

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :timezone, presence: true

  before_validation :normalize_code

  scope :by_name, -> { order(:name) }

  def outstanding_balance_cents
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
