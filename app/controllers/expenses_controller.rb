class ExpensesController < ApplicationController
  before_action :require_login!
  before_action :set_expense, only: %i[show edit update destroy]
  before_action :load_collections, only: %i[new create edit update index]

  def index
    @expenses = current_user.expenses.includes(:category, :account, :payment_method, :merchant, :currency, :tags).recent_first
    @expenses = @expenses.where(category_id: params[:category_id]) if params[:category_id].present?
    @expenses = @expenses.where(account_id: params[:account_id]) if params[:account_id].present?
    @expenses = @expenses.where(payment_method_id: params[:payment_method_id]) if params[:payment_method_id].present?
    if params[:from].present?
      from = Date.parse(params[:from]) rescue nil
      @expenses = @expenses.where("spent_on >= ?", from) if from
    end
    if params[:to].present?
      to = Date.parse(params[:to]) rescue nil
      @expenses = @expenses.where("spent_on <= ?", to) if to
    end
    if params[:q].present?
      q = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q].to_s.strip)}%"
      @expenses = @expenses.left_joins(:merchant).where("expenses.description ILIKE ? OR merchants.name ILIKE ?", q, q)
    end
  end

  def show; end

  def new
    @expense = current_user.expenses.new(spent_on: Date.current, currency: current_user.default_currency)
  end

  def edit; end

  def create
    @expense = current_user.expenses.new(expense_params)
    @expense.currency ||= @expense.account&.currency || current_user.default_currency
    if @expense.save
      sync_tags(@expense)
      redirect_to expenses_path, notice: "Расход добавлен."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @expense.assign_attributes(expense_params)
    @expense.currency ||= @expense.account&.currency || current_user.default_currency
    if @expense.save
      sync_tags(@expense)
      redirect_to expenses_path, notice: "Расход обновлён."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @expense.destroy
    redirect_to expenses_path, notice: "Расход удалён."
  end

  private

  def set_expense
    @expense = current_user.expenses.find(params[:id])
  end

  def load_collections
    @categories = current_user.categories.expenses.order(:name)
    @accounts = current_user.accounts.includes(:currency).order(:name)
    @payment_methods = PaymentMethod.active.order(:name)
    @merchants = current_user.merchants.order(:name)
    @tags = current_user.tags.order(:name)
  end

  def expense_params
    params.require(:expense).permit(:amount, :spent_on, :description, :category_id, :account_id, :payment_method_id, :merchant_id, :currency_id, tag_ids: [])
  end

  def sync_tags(expense)
    return unless params[:expense].key?(:tag_ids)
    ids = Array(params[:expense][:tag_ids]).reject(&:blank?).map(&:to_i)
    expense.tag_ids = current_user.tags.where(id: ids).pluck(:id)
  end
end
