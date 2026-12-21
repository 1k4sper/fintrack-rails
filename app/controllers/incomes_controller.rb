class IncomesController < ApplicationController
  before_action :require_login!
  before_action :set_income, only: %i[show edit update destroy]
  before_action :load_collections, only: %i[new create edit update index]

  def index
    @incomes = current_user.incomes.includes(:category, :account, :currency).recent_first
    @incomes = @incomes.where(category_id: params[:category_id]) if params[:category_id].present?
    @incomes = @incomes.where(account_id: params[:account_id]) if params[:account_id].present?
  end

  def show; end

  def new
    @income = current_user.incomes.new(received_on: Date.current, currency: current_user.default_currency)
  end

  def edit; end

  def create
    @income = current_user.incomes.new(income_params)
    @income.currency ||= @income.account&.currency || current_user.default_currency
    if @income.save
      redirect_to incomes_path, notice: "Доход добавлен."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @income.assign_attributes(income_params)
    @income.currency ||= @income.account&.currency || current_user.default_currency
    if @income.save
      redirect_to incomes_path, notice: "Доход обновлён."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @income.destroy
    redirect_to incomes_path, notice: "Доход удалён."
  end

  private

  def set_income
    @income = current_user.incomes.find(params[:id])
  end

  def load_collections
    @categories = current_user.categories.incomes.order(:name)
    @accounts = current_user.accounts.includes(:currency).order(:name)
  end

  def income_params
    params.require(:income).permit(:amount, :received_on, :source, :description, :category_id, :account_id, :currency_id)
  end
end
