module Api
  module V1
    class BudgetsController < BaseController
      before_action :set_budget, only: %i[show update destroy]
      def index
        render json: current_user.budgets.includes(:category, :currency).order(period_month: :desc).map { |b| json(b) }
      end
      def show; render json: json(@budget); end
      def create
        b = current_user.budgets.new(params.require(:budget).permit(:category_id, :currency_id, :period_month, :limit_amount))
        b.period_month = b.period_month.beginning_of_month if b.period_month
        b.save ? render(json: json(b), status: :created) : render_errors(b)
      end
      def update
        @budget.assign_attributes(params.require(:budget).permit(:category_id, :currency_id, :period_month, :limit_amount))
        @budget.period_month = @budget.period_month.beginning_of_month if @budget.period_month
        @budget.save ? render(json: json(@budget)) : render_errors(@budget)
      end
      def destroy; @budget.destroy; head :no_content; end
      private
      def set_budget; @budget = current_user.budgets.find(params[:id]); end
      def json(b)
        spent = b.spent_amount
        { id: b.id, period_month: b.period_month, category: b.category.name, category_id: b.category_id, limit_amount: b.limit_amount, spent_amount: spent, currency: b.currency.code }
      end
    end
  end
end
