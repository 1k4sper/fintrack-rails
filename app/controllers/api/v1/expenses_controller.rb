module Api
  module V1
    class ExpensesController < BaseController
      before_action :set_expense, only: %i[show update destroy]

      def index
        items = current_user.expenses.includes(:category, :account, :payment_method, :merchant, :currency, :tags).recent_first
        items = items.where(category_id: params[:category_id]) if params[:category_id].present?
        items = items.where(account_id: params[:account_id]) if params[:account_id].present?
        render json: items.map { |e| expense_json(e) }
      end

      def show
        render json: expense_json(@expense)
      end

      def create
        expense = current_user.expenses.new(expense_params)
        expense.currency ||= expense.account&.currency || current_user.default_currency
        if expense.save
          sync_tags(expense)
          render json: expense_json(expense), status: :created
        else
          render_errors(expense)
        end
      end

      def update
        @expense.assign_attributes(expense_params)
        @expense.currency ||= @expense.account&.currency || current_user.default_currency
        if @expense.save
          sync_tags(@expense)
          render json: expense_json(@expense)
        else
          render_errors(@expense)
        end
      end

      def destroy
        @expense.destroy
        head :no_content
      end

      private

      def set_expense
        @expense = current_user.expenses.find(params[:id])
      end

      def expense_params
        params.require(:expense).permit(:amount, :spent_on, :description, :category_id, :account_id, :payment_method_id, :merchant_id, :currency_id, tag_ids: [])
      end

      def sync_tags(expense)
        return unless params[:expense]&.key?(:tag_ids)
        ids = Array(params[:expense][:tag_ids]).reject(&:blank?).map(&:to_i)
        expense.tag_ids = current_user.tags.where(id: ids).pluck(:id)
      end

      def expense_json(e)
        {
          id: e.id,
          amount: e.amount,
          spent_on: e.spent_on,
          description: e.description,
          category: e.category&.name,
          category_id: e.category_id,
          account: e.account&.name,
          account_id: e.account_id,
          payment_method: e.payment_method&.name,
          payment_method_id: e.payment_method_id,
          merchant: e.merchant&.name,
          merchant_id: e.merchant_id,
          currency: e.currency&.code,
          tags: e.tags.map(&:name)
        }
      end
    end
  end
end
