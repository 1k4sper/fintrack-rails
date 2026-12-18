class Currency < ApplicationRecord
  has_many :users, foreign_key: :default_currency_id, dependent: :nullify, inverse_of: :default_currency
  has_many :accounts, dependent: :restrict_with_error
  has_many :expenses, dependent: :restrict_with_error
  has_many :incomes, dependent: :restrict_with_error
  has_many :budgets, dependent: :restrict_with_error

  validates :code, presence: true, uniqueness: true
  validates :name, presence: true

  def label
    symbol.present? ? "#{name} (#{symbol})" : name
  end
end
