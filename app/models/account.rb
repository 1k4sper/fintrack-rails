class Account < ApplicationRecord
  TYPES = {
    "cash" => "Наличные",
    "card" => "Банковская карта",
    "bank" => "Банковский счёт",
    "savings" => "Накопительный счёт"
  }.freeze

  belongs_to :user
  belongs_to :currency
  has_many :expenses, dependent: :restrict_with_error
  has_many :incomes, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { scope: :user_id }
  validates :account_type, presence: true, inclusion: { in: TYPES.keys }

  def type_label
    TYPES[account_type] || account_type
  end

  def display_name
    "#{name} (#{currency.code})"
  end
end
