module Api
  module V1
    class IncomesController < BaseController
      before_action :set_income, only: %i[show update destroy]

      def index
        items = current_user.incomes.includes(:category, :account, :currency).recent_first
        render json: items.map { |i| income_json(i) }
      end

      def show; render json: income_json(@income); end

      def create
        income = current_user.incomes.new(income_params)
        income.currency ||= income.account&.currency || current_user.default_currency
        if income.save
          render json: income_json(income), status: :created
        else
          render_errors(income)
        end
      end

      def update
        @income.assign_attributes(income_params)
        @income.currency ||= @income.account&.currency || current_user.default_currency
        if @income.save
          render json: income_json(@income)
        else
          render_errors(@income)
        end
      end

      def destroy
        @income.destroy
        head :no_content
      end

      private

      def set_income; @income = current_user.incomes.find(params[:id]); end
      def income_params
        params.require(:income).permit(:amount, :received_on, :source, :description, :category_id, :account_id, :currency_id)
      end
      def income_json(i)
        { id: i.id, amount: i.amount, received_on: i.received_on, source: i.source, description: i.description,
          category: i.category&.name, category_id: i.category_id, account: i.account&.name, account_id: i.account_id, currency: i.currency&.code }
      end
    end
  end
end
