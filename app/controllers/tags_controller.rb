class TagsController < ApplicationController
  before_action :require_login!
  before_action :set_tag, only: %i[edit update destroy]

  def index
    @tags = current_user.tags.order(:name)
  end

  def new
    @tag = current_user.tags.new
  end

  def edit; end

  def create
    @tag = current_user.tags.new(tag_params)
    if @tag.save
      redirect_to tags_path, notice: "Тег создан."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @tag.update(tag_params)
      redirect_to tags_path, notice: "Тег обновлён."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @tag.destroy
    redirect_to tags_path, notice: "Тег удалён."
  end

  private

  def set_tag
    @tag = current_user.tags.find(params[:id])
  end

  def tag_params
    params.require(:tag).permit(:name)
  end
end
