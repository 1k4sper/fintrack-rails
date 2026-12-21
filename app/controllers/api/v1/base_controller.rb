module Api
  module V1
    class BaseController < ActionController::API
      before_action :authenticate_api_user!

      private

      attr_reader :current_user

      def authenticate_api_user!
        token = request.headers["Authorization"].to_s.sub(/^Bearers+/i, "")
        @current_user = User.find_by(api_token: token) if token.present?
        render json: { error: "Требуется авторизация (Bearer token)" }, status: :unauthorized unless @current_user
      end

      def render_errors(record)
        render json: { error: "Ошибка валидации", details: record.errors.full_messages }, status: :unprocessable_entity
      end
    end
  end
end
