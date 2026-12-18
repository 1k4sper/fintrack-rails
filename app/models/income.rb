class Income < ApplicationRecord
  belongs_to :user
  belongs_to :category
  belongs_to :account
  belongs_to :currency

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :received_on, presence: true

  scope :recent_first, -> { order(received_on: :desc, created_at: :desc) }
end
