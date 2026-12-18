class Budget < ApplicationRecord
  belongs_to :user
  belongs_to :category
  belongs_to :currency

  validates :period_month, presence: true
  validates :limit_amount, presence: true, numericality: { greater_than: 0 }
  validates :category_id, uniqueness: { scope: [:user_id, :period_month], message: "уже имеет лимит на этот месяц" }

  def month_label
    I18n.l(period_month, format: "%B %Y") rescue period_month.strftime("%m.%Y")
  end

  def spent_amount
    from = period_month.beginning_of_month
    to = period_month.end_of_month
    user.expenses.where(category_id: category_id, spent_on: from..to).sum(:amount)
  end
end
