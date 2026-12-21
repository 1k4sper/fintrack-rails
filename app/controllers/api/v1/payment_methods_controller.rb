module Api
  module V1
    class PaymentMethodsController < BaseController
      before_action :set_pm, only: %i[show update destroy]
      def index; render json: PaymentMethod.order(:name).select(:id, :name, :active); end
      def show; render json: @pm; end
      def create
        pm = PaymentMethod.new(params.require(:payment_method).permit(:name, :active))
        pm.save ? render(json: pm, status: :created) : render_errors(pm)
      end
      def update
        @pm.update(params.require(:payment_method).permit(:name, :active)) ? render(json: @pm) : render_errors(@pm)
      end
      def destroy; @pm.destroy; head :no_content; end
      private
      def set_pm; @pm = PaymentMethod.find(params[:id]); end
    end
  end
end
