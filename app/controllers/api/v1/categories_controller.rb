module Api
  module V1
    class CategoriesController < BaseController
      before_action :set_category, only: %i[show update destroy]

      def index
        render json: current_user.categories.order(:kind, :name).map { |c| json(c) }
      end
      def show; render json: json(@category); end
      def create
        c = current_user.categories.new(params.require(:category).permit(:name, :kind, :color))
        c.save ? render(json: json(c), status: :created) : render_errors(c)
      end
      def update
        @category.update(params.require(:category).permit(:name, :kind, :color)) ? render(json: json(@category)) : render_errors(@category)
      end
      def destroy; @category.destroy; head :no_content; end

      private
      def set_category; @category = current_user.categories.find(params[:id]); end
      def json(c); { id: c.id, name: c.name, kind: c.kind, kind_label: c.kind_label, color: c.color }; end
    end
  end
end
