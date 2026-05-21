class LineItem < ApplicationRecord
  belongs_to :invoice

  validates :description, presence: true
  validates :quantity, numericality: { greater_than: 0 }
  validates :unit_price_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :tax_rate_bps, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 10_000 }

  before_save :recalculate_amount

  def subtotal_cents
    (quantity * unit_price_cents).round
  end

  def tax_cents
    (subtotal_cents * tax_rate_bps / 10_000.0).round
  end

  private

  def recalculate_amount
    self.amount_cents = subtotal_cents + tax_cents
  end
end
