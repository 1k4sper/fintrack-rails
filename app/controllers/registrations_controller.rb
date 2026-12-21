class RegistrationsController < ApplicationController
  layout "auth"

  def new
    redirect_to dashboard_path if logged_in?
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    @user.role = Role.find_by(code: "user") || Role.first
    @user.default_currency = Currency.find_by(code: "RUB") || Currency.first

    if @user.save
      seed_defaults_for(@user)
      session[:user_id] = @user.id
      redirect_to dashboard_path, notice: "Аккаунт создан. Добро пожаловать в FinTrack!"
    else
      flash.now[:alert] = "Не удалось создать аккаунт. Проверьте поля."
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end

  def seed_defaults_for(user)
    rub = user.default_currency || Currency.find_by(code: "RUB")
    return unless rub

    Account.find_or_create_by!(user: user, name: "Основной счёт") do |a|
      a.account_type = "card"
      a.currency = rub
      a.balance = 0
    end

    %w[Продукты Транспорт Жильё Здоровье Развлечения Подписки Другое].each do |name|
      user.categories.find_or_create_by!(name: name, kind: "expense") do |c|
        c.color = "#6366f1"
      end
    end
    %w[Зарплата Фриланс Подарок].each do |name|
      user.categories.find_or_create_by!(name: name, kind: "income") do |c|
        c.color = "#22c55e"
      end
    end
  end
end
