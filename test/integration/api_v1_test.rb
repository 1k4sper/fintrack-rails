require "test_helper"

class ApiV1Test < ActionDispatch::IntegrationTest
  setup { setup_fintrack_data }

  test "login returns bearer token" do
    post "/api/v1/login", params: { email: @user.email, password: "password123" }.to_json,
                          headers: { "Content-Type" => "application/json" }
    assert_response :success
    assert_equal @user.api_token, JSON.parse(response.body)["token"]
  end

  test "expenses require authentication" do
    get "/api/v1/expenses"
    assert_response :unauthorized
  end

  test "creates expense and returns readable category and account names" do
    post "/api/v1/expenses",
      params: {
        expense: {
          amount: 450, spent_on: Date.current, description: "Обед",
          category_id: @expense_category.id, account_id: @account.id,
          payment_method_id: @card.id, currency_id: @rub.id
        }
      }.to_json,
      headers: api_headers(@user)

    assert_response :created
    body = JSON.parse(response.body)
    assert_equal "Продукты", body["category"]
    assert_equal "Основная карта", body["account"]
    assert_equal "Банковская карта", body["payment_method"]
  end

  test "summary returns total expenses by category" do
    @user.expenses.create!(amount: 450, spent_on: Date.current,
      category: @expense_category, account: @account, payment_method: @card, currency: @rub)

    get "/api/v1/summary", params: { from: Date.current.beginning_of_month, to: Date.current.end_of_month },
                           headers: api_headers(@user)
    assert_response :success
    body = JSON.parse(response.body)
    assert_equal 450.0, body["total_expenses"].to_f
    assert_equal 450.0, body["by_category"]["Продукты"].to_f
  end
end
