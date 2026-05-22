class Supplier < ApplicationRecord
  CATEGORIES = %w[food_beverage linens maintenance utilities laundry amenities].freeze

  has_many :invoices, dependent: :restrict_with_error
  has_many :hotels, -> { distinct }, through: :invoices

  validates :name, presence: true
  validates :category, inclusion: { in: CATEGORIES, allow_blank: false }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :tax_id, uniqueness: { allow_blank: false }

  scope :active, -> { where(active: true) }
  scope :in_category, ->(cat) { where(category: cat) }

  # Category not cannot be null at the DB level, so we don't really need to specify :categroy in count(),
  # but it's fine to be specific.
  def self.category_counts
    all.group(:category).count(:category)
  end

  # Category not cannot be null at the DB level, so we don't really need to specify :categroy in count(),
  # but it's fine to be specific.
  def self.active_category_counts
    active.group(:category).count(:category)
  end

  # BAD BAD BAD, loads all suppliers for no reason, lean on the db instead
#  def self.category_counts
#    result = {}
#    all.each do |supplier|
#      result[supplier.category] ||= 0
#      result[supplier.category] += 1
#    end
#    result
#  end
end
