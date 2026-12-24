ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module FintrackTestHelpers
  def setup_fintrack_data
    @role = Role.find_or_create_by!(code: "user") { |r| r.name = "Пользователь" }
    @rub  = Currency.find_or_create_by!(code: "RUB") { |c| c.name = "Российский рубль"; c.symbol = "₽" }
    @card = PaymentMethod.find_or_create_by!(name: "Банковская карта") { |pm| pm.active = true }

    @user = User.create!(
      name: "Тестовый пользователь",
      email: "test-#{SecureRandom.hex(4)}@fintrack.local",
      password: "password123",
      password_confirmation: "password123",
      role: @role,
      default_currency: @rub
    )

    @expense_category = @user.categories.create!(name: "Продукты", kind: "expense", color: "#22c55e")
    @income_category  = @user.categories.create!(name: "Зарплата", kind: "income", color: "#16a34a")
    @account  = @user.accounts.create!(name: "Основная карта", account_type: "card", currency: @rub, balance: 0)
    @merchant = @user.merchants.create!(name: "Пятёрочка")
    @tag      = @user.tags.create!(name: "семья")
  end

  def log_in_as(user)
    post "/login", params: { email: user.email, password: "password123" }
  end

  def api_headers(user)
    user.ensure_api_token
    user.save! if user.changed?
    { "Authorization" => "Bearer #{user.api_token}", "Content-Type" => "application/json" }
  end
end

class ActiveSupport::TestCase
  include FintrackTestHelpers
end
