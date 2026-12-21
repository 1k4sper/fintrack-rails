class AccountsController < ApplicationController
  before_action :require_login!
  before_action :set_account, only: %i[show edit update destroy]

  def index
    @accounts = current_user.accounts.includes(:currency).order(:name)
  end

  def show; end

  def new
    @account = current_user.accounts.new(currency: current_user.default_currency, account_type: "card")
  end

  def edit; end

  def create
    @account = current_user.accounts.new(account_params)
    if @account.save
      redirect_to accounts_path, notice: "Счёт создан."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @account.update(account_params)
      redirect_to accounts_path, notice: "Счёт обновлён."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @account.destroy
      redirect_to accounts_path, notice: "Счёт удалён."
    else
      redirect_to accounts_path, alert: "Нельзя удалить счёт: есть связанные операции."
    end
  end

  private

  def set_account
    @account = current_user.accounts.find(params[:id])
  end

  def account_params
    params.require(:account).permit(:name, :account_type, :balance, :currency_id)
  end
end
