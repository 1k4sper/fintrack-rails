require "test_helper"

class ReportsExportTest < ActionDispatch::IntegrationTest
  setup { setup_fintrack_data }

  test "export downloads CSV with readable names" do
    @user.expenses.create!(amount: 350, spent_on: Date.current, description: "Продукты",
      category: @expense_category, account: @account, payment_method: @card,
      merchant: @merchant, currency: @rub, tags: [@tag])

    log_in_as(@user)
    get "/reports/export", params: { from: Date.current.beginning_of_month, to: Date.current.end_of_month }

    assert_response :success
    assert_match /text\/csv/, response.content_type
    assert_includes response.body, "Продукты"
    assert_includes response.body, "Основная карта"
    assert_includes response.body, "семья"
  end
end
