class DashboardController < ApplicationController
  before_action :require_login!

  def index
    @month_start = Date.current.beginning_of_month
    @month_end = Date.current.end_of_month

    expenses_scope = current_user.expenses.where(spent_on: @month_start..@month_end)
    incomes_scope = current_user.incomes.where(received_on: @month_start..@month_end)

    @expenses_total = expenses_scope.sum(:amount)
    @incomes_total = incomes_scope.sum(:amount)
    @balance = @incomes_total - @expenses_total
    @operations_count = expenses_scope.count

    @recent_expenses = current_user.expenses.includes(:category, :account, :payment_method, :merchant, :currency).recent_first.limit(8)

    @by_category = expenses_scope.joins(:category)
                                 .group("categories.name", "categories.color")
                                 .sum(:amount)
                                 .map { |(name, color), sum| { name: name, color: color, sum: sum } }
                                 .sort_by { |x| -x[:sum] }

    @budget_alerts = current_user.budgets.includes(:category, :currency).where(period_month: @month_start).map do |b|
      spent = b.spent_amount
      { budget: b, spent: spent, over: spent > b.limit_amount }
    end
  end
end
