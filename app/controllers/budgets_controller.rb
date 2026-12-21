class BudgetsController < ApplicationController
  before_action :require_login!
  before_action :set_budget, only: %i[edit update destroy]
  before_action :load_collections, only: %i[new create edit update]

  def index
    @budgets = current_user.budgets.includes(:category, :currency).order(period_month: :desc).order('categories.name')
  end

  def new
    @budget = current_user.budgets.new(period_month: Date.current.beginning_of_month, currency: current_user.default_currency)
  end

  def edit; end

  def create
    @budget = current_user.budgets.new(budget_params)
    @budget.period_month = @budget.period_month.beginning_of_month if @budget.period_month
    if @budget.save
      redirect_to budgets_path, notice: "Р‘СЋРґР¶РµС‚ СѓСЃС‚Р°РЅРѕРІР»РµРЅ."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @budget.assign_attributes(budget_params)
    @budget.period_month = @budget.period_month.beginning_of_month if @budget.period_month
    if @budget.save
      redirect_to budgets_path, notice: "Р‘СЋРґР¶РµС‚ РѕР±РЅРѕРІР»С‘РЅ."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @budget.destroy
    redirect_to budgets_path, notice: "Р‘СЋРґР¶РµС‚ СѓРґР°Р»С‘РЅ."
  end

  private

  def set_budget
    @budget = current_user.budgets.find(params[:id])
  end

  def load_collections
    @categories = current_user.categories.expenses.order(:name)
    @currencies = Currency.order(:code)
  end

  def budget_params
    params.require(:budget).permit(:category_id, :currency_id, :period_month, :limit_amount)
  end
end

