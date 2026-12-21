class CategoriesController < ApplicationController
  before_action :require_login!
  before_action :set_category, only: %i[edit update destroy]

  def index
    @categories = current_user.categories.order(:kind, :name)
  end

  def new
    @category = current_user.categories.new(kind: "expense", color: "#6366f1")
  end

  def edit; end

  def create
    @category = current_user.categories.new(category_params)
    if @category.save
      redirect_to categories_path, notice: "Категория создана."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @category.update(category_params)
      redirect_to categories_path, notice: "Категория обновлена."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @category.destroy
      redirect_to categories_path, notice: "Категория удалена."
    else
      redirect_to categories_path, alert: "Нельзя удалить категорию: она используется в операциях."
    end
  end

  private

  def set_category
    @category = current_user.categories.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name, :kind, :color)
  end
end
