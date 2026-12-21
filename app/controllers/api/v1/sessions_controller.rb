module Api
  module V1
    class SessionsController < ActionController::API
      def create
        user = User.find_by(email: params[:email].to_s.strip.downcase)
        if user&.authenticate(params[:password].to_s)
          user.ensure_api_token
          user.save! if user.changed?
          render json: { token: user.api_token, user: { id: user.id, name: user.name, email: user.email } }
        else
          render json: { error: "Неверный email или пароль" }, status: :unauthorized
        end
      end
    end
  end
end
