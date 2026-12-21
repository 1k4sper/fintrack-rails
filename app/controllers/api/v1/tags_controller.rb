module Api
  module V1
    class TagsController < BaseController
      before_action :set_tag, only: %i[show update destroy]
      def index; render json: current_user.tags.order(:name).select(:id, :name); end
      def show; render json: @tag; end
      def create
        t = current_user.tags.new(params.require(:tag).permit(:name))
        t.save ? render(json: t, status: :created) : render_errors(t)
      end
      def update
        @tag.update(params.require(:tag).permit(:name)) ? render(json: @tag) : render_errors(@tag)
      end
      def destroy; @tag.destroy; head :no_content; end
      private
      def set_tag; @tag = current_user.tags.find(params[:id]); end
    end
  end
end
