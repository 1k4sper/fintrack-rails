class Tag < ApplicationRecord
  belongs_to :user
  has_many :expense_tags, dependent: :destroy
  has_many :expenses, through: :expense_tags

  validates :name, presence: true, uniqueness: { scope: :user_id }
end
