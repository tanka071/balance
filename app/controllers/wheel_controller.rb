class WheelController < ApplicationController
  before_action :require_authentication

  def show
    @days = current_user.days
      .where("sphere_scores IS NOT NULL AND sphere_scores != '{}' AND sphere_scores != 'null'")
      .order(date: :desc)

    if params[:date].present?
      @current_day = current_user.days.find_by(date: params[:date])
    end
    @current_day ||= @days.first

    @period_scores = calculate_period_scores(@days)
  end

  private

  def calculate_period_scores(days)
    totals = Hash.new(0)
    days.each do |day|
      scores = day.sphere_scores
      scores = JSON.parse(scores) if scores.is_a?(String) rescue next
      next unless scores.is_a?(Hash) && scores.present?
      scores.each { |sphere, count| totals[sphere] += count.to_i }
    end

    max = totals.values.max || 1
    totals.transform_values { |v| (v.to_f / max * 100).round }
  end
end
