class DaysController < ApplicationController
  before_action :require_authentication

  def index
    @days = current_user.days.order(date: :desc)
  end

  def show
    @day = current_user.days.includes(:entries, :observations).find(params[:id])
  end

  def new
    @day = current_user.days.new(date: Date.today)
  end

  def create
    @day = current_user.days.new(day_params)

    if current_user.free?
      @day.processing_status = :completed
      @day.save!
      @day.recalculate_sphere_scores!
      redirect_to @day, notice: t("flash.day_created")
    else
      @day.save!
      DayProcessingJob.perform_later(@day.id)
      redirect_to @day, notice: t("flash.day_processing")
    end
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_entity
  end

  private

  def day_params
    if current_user.free?
      params.require(:day).permit(:date, entries_attributes: [:sphere, :task, :feelings, :notes])
    else
      params.require(:day).permit(:date, :raw_input)
    end
  end
end
