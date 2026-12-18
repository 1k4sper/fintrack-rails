class ExpenseTag < ApplicationRecord
  belongs_to :expense
  belongs_to :tag

  validates :tag_id, uniqueness: { scope: :expense_id }
end
