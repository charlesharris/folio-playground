class Invoice < ApplicationRecord
  STATUSES = %w[draft sent paid overdue void].freeze

  belongs_to :hotel
  belongs_to :supplier
  has_many :line_items, dependent: :destroy
  has_many :payments, dependent: :destroy

  accepts_nested_attributes_for :line_items, allow_destroy: true,
    reject_if: :all_blank

  validates :number, presence: true, uniqueness: { scope: :supplier_id }
  validates :status, inclusion: { in: STATUSES }
  validates :currency, presence: true, length: { is: 3 }
  validates :issue_date, :due_date, presence: true
  validate :due_after_issue

  scope :unpaid,   -> { where.not(status: %w[paid void]) }
  scope :paid,     -> { where(status: "paid") }
  scope :overdue,  -> { unpaid.where("due_date < ?", Date.current) }
  scope :for_hotel, ->(hotel) { where(hotel: hotel) }
  scope :recent,   -> { order(issue_date: :desc) }

  before_save :recalculate_totals

  def total_amount
    total_cents / 100.0
  end

  def amount_paid_cents
    payments.pluck(:amount_cents).sum
  end

#  Use pluck over loading an array and mapping to get the cents,
#  both simpler and safer on larger tables.
#  def amount_paid_cents
#    payments.to_a.map(&:amount_cents)
#      .inject(0) { |sum, cents| sum + cents }
#  end

  # prefer grouping and summing in the database instead of loading everything
  # into memory and totalling up with Ruby.
  def self.totals_by_status
    Invoice.all.group(:status).sum(:total_cents)
  end

# Boo, hiss
#  def self.totals_by_status
#    Invoice.all.each_with_object({}) do |invoice, totals|
#      totals[invoice.status] ||= 0
#      totals[invoice.status] += invoice.total_cents
#    end
#  end

  def balance_cents
    total_cents - amount_paid_cents
  end

  def fully_paid?
    balance_cents <= 0 && total_cents.positive?
  end

  def mark_overdue_if_needed!
    return if %w[paid void].include?(status)
    update!(status: "overdue") if due_date < Date.current
  end

  private

  # Ensure we exclude any records marked for destruction since this runs on before_save.
  # We could consider using an after_commit, but only if we didn't care about data accuracy/integrity 
  # being ensured at all times.
  def recalculate_totals
    subtotal = line_items.reject(&:marked_for_destruction?)
      .sum { |li| li.subtotal_cents }
    tax = line_items.reject(&:marked_for_destruction?)
      .sum { |li| li.tax_cents }

    self.subtotal_cents = subtotal
    self.tax_cents = tax
    self.total_cents = subtotal + tax
  end

  def due_after_issue
    return if due_date.blank? || issue_date.blank?
    errors.add(:due_date, "must be on or after issue_date") if due_date < issue_date
  end
end
