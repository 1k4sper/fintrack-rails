require "csv"

class ReportsController < ApplicationController
  before_action :require_login!

  def export
    from = parse_date(params[:from]) || Date.current.beginning_of_month
    to = parse_date(params[:to]) || Date.current.end_of_month

    items = current_user.expenses
                        .includes(:category, :account, :payment_method, :merchant, :currency, :tags)
                        .where(spent_on: from..to)
                        .recent_first

    csv = CSV.generate(headers: true, col_sep: ";") do |file|
      file << ["Дата", "Сумма", "Валюта", "Категория", "Счёт", "Способ оплаты", "Контрагент", "Теги", "Описание"]
      items.each do |e|
        file << [
          e.spent_on, e.amount, e.currency.code, e.category.name, e.account.name,
          e.payment_method.name, e.merchant&.name, e.tags.map(&:name).join(", "), e.description
        ]
      end
    end

    send_data "\uFEFF#{csv}", filename: "fintrack-expenses-#{from}-#{to}.csv",
                             type: "text/csv; charset=utf-8", disposition: "attachment"
  end

  def index
    @from = parse_date(params[:from]) || Date.current.beginning_of_month
    @to = parse_date(params[:to]) || Date.current.end_of_month

    scope = current_user.expenses.where(spent_on: @from..@to)
    @total = scope.sum(:amount)
    @count = scope.count
    @average = @count.positive? ? (@total / @count) : 0

    @by_category = scope.joins(:category).group("categories.name").sum(:amount).sort_by { |_, v| -v }
    @by_payment = scope.joins(:payment_method).group("payment_methods.name").sum(:amount).sort_by { |_, v| -v }
    @by_day = scope.group(:spent_on).sum(:amount).sort_by { |d, _| d }
  end

  private

  def parse_date(value)
    Date.parse(value.to_s)
  rescue ArgumentError
    nil
  end
end
