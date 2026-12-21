class SessionsController < ApplicationController
  layout "auth"

  def new
    redirect_to dashboard_path if logged_in?
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password].to_s)
      session[:user_id] = user.id
      redirect_to dashboard_path, notice: "Вы успешно вошли в систему."
    else
      flash.now[:alert] = "Неверный email или пароль."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to login_path, notice: "Вы вышли из системы."
  end
end
