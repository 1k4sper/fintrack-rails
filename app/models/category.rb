class Category < ApplicationRecord
  KINDS = %w[expense income].freeze

  belongs_to :user, optional: true
  has_many :expenses, dependent: :restrict_with_error
  has_many :incomes, dependent: :restrict_with_error
  has_many :budgets, dependent: :destroy

  validates :name, presence: true
  validates :kind, presence: true, inclusion: { in: KINDS }
  validates :name, uniqueness: { scope: [:user_id, :kind] }

  scope :for_user, ->(user) { where(user_id: [nil, user.id]) }
  scope :expenses, -> { where(kind: "expense") }
  scope :incomes, -> { where(kind: "income") }

  def kind_label
    kind == "income" ? "Доход" : "Расход"
  end
end
