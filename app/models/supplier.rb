class Supplier < ApplicationRecord
  CATEGORIES = %w[food_beverage linens maintenance utilities laundry amenities].freeze

  has_many :invoices, dependent: :restrict_with_error
  has_many :hotels, -> { distinct }, through: :invoices

  validates :name, presence: true
  validates :category, inclusion: { in: CATEGORIES, allow_blank: true }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :tax_id, uniqueness: { allow_blank: true }

  scope :active, -> { where(active: true) }
  scope :in_category, ->(cat) { where(category: cat) }
end
