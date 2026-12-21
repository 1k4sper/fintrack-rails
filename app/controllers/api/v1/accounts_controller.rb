module Api
  module V1
    class AccountsController < BaseController
      before_action :set_account, only: %i[show update destroy]
      def index
        render json: current_user.accounts.includes(:currency).order(:name).map { |a| json(a) }
      end
      def show; render json: json(@account); end
      def create
        a = current_user.accounts.new(params.require(:account).permit(:name, :account_type, :balance, :currency_id))
        a.save ? render(json: json(a), status: :created) : render_errors(a)
      end
      def update
        @account.update(params.require(:account).permit(:name, :account_type, :balance, :currency_id)) ? render(json: json(@account)) : render_errors(@account)
      end
      def destroy; @account.destroy; head :no_content; end
      private
      def set_account; @account = current_user.accounts.find(params[:id]); end
      def json(a); { id: a.id, name: a.name, account_type: a.account_type, account_type_label: a.type_label, balance: a.balance, currency: a.currency.code, currency_name: a.currency.name }; end
    end
  end
end
