require "test_helper"

class ExpenseTest < ActiveSupport::TestCase
  setup { setup_fintrack_data }

  test "creates expense with readable dictionary names" do
    expense = @user.expenses.create!(
      amount: 500, spent_on: Date.current, description: "Продукты на неделю",
      category: @expense_category, account: @account, payment_method: @card,
      merchant: @merchant, currency: @rub, tags: [@tag]
    )

    assert_equal "Продукты", expense.category.name
    assert_equal "Основная карта", expense.account.name
    assert_equal "Банковская карта", expense.payment_method.name
    assert_equal "Пятёрочка", expense.merchant.name
    assert_equal ["семья"], expense.tags.map(&:name)
  end

  test "rejects expense with zero or negative amount" do
    expense = @user.expenses.new(
      amount: 0, spent_on: Date.current,
      category: @expense_category, account: @account, payment_method: @card, currency: @rub
    )
    assert_not expense.valid?
    assert expense.errors[:amount].any?
  end
end
