module Api
  module V1
    class ReportsController < BaseController
      def summary
        from = parse_date(params[:from]) || Date.current.beginning_of_month
        to = parse_date(params[:to]) || Date.current.end_of_month
        scope = current_user.expenses.where(spent_on: from..to)
        by_category = scope.joins(:category).group("categories.name").sum(:amount)
        render json: {
          from: from, to: to,
          total_expenses: scope.sum(:amount),
          operations_count: scope.count,
          by_category: by_category
        }
      end

      private
      def parse_date(v); Date.parse(v.to_s) rescue nil; end
    end
  end
end
