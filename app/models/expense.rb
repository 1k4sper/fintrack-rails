class Expense < ApplicationRecord
  belongs_to :user
  belongs_to :category
  belongs_to :account
  belongs_to :payment_method
  belongs_to :merchant, optional: true
  belongs_to :currency
  has_many :expense_tags, dependent: :destroy
  has_many :tags, through: :expense_tags

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :spent_on, presence: true

  scope :recent_first, -> { order(spent_on: :desc, created_at: :desc) }
end
