module Api
  module V1
    class MerchantsController < BaseController
      before_action :set_merchant, only: %i[show update destroy]
      def index; render json: current_user.merchants.order(:name).select(:id, :name); end
      def show; render json: @merchant; end
      def create
        m = current_user.merchants.new(params.require(:merchant).permit(:name))
        m.save ? render(json: m, status: :created) : render_errors(m)
      end
      def update
        @merchant.update(params.require(:merchant).permit(:name)) ? render(json: @merchant) : render_errors(@merchant)
      end
      def destroy; @merchant.destroy; head :no_content; end
      private
      def set_merchant; @merchant = current_user.merchants.find(params[:id]); end
    end
  end
end
