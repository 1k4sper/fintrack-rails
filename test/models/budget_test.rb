require "test_helper"

class BudgetTest < ActiveSupport::TestCase
  setup { setup_fintrack_data }

  test "spent_amount sums expenses of the category for the budget month" do
    month = Date.current.beginning_of_month
    @user.expenses.create!(amount: 300, spent_on: month + 1.day,
      category: @expense_category, account: @account, payment_method: @card, currency: @rub)
    @user.expenses.create!(amount: 200, spent_on: month + 2.days,
      category: @expense_category, account: @account, payment_method: @card, currency: @rub)

    budget = @user.budgets.create!(category: @expense_category, currency: @rub,
      period_month: month, limit_amount: 1000)

    assert_equal 500, budget.spent_amount
  end

  test "rejects duplicate budget for same category and month" do
    month = Date.current.beginning_of_month
    @user.budgets.create!(category: @expense_category, currency: @rub,
      period_month: month, limit_amount: 1000)
    duplicate = @user.budgets.new(category: @expense_category, currency: @rub,
      period_month: month, limit_amount: 2000)

    assert_not duplicate.valid?
  end
end
