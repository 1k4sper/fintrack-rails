class MerchantsController < ApplicationController
  before_action :require_login!
  before_action :set_merchant, only: %i[edit update destroy]

  def index
    @merchants = current_user.merchants.order(:name)
  end

  def new
    @merchant = current_user.merchants.new
  end

  def edit; end

  def create
    @merchant = current_user.merchants.new(merchant_params)
    if @merchant.save
      redirect_to merchants_path, notice: "Контрагент добавлен."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @merchant.update(merchant_params)
      redirect_to merchants_path, notice: "Контрагент обновлён."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @merchant.destroy
    redirect_to merchants_path, notice: "Контрагент удалён."
  end

  private

  def set_merchant
    @merchant = current_user.merchants.find(params[:id])
  end

  def merchant_params
    params.require(:merchant).permit(:name)
  end
end
