class DashboardController < ApplicationController
  before_action :require_authentication

  def show
    @latest_day = current_user.days.order(date: :desc).first
    @recent_days = current_user.days.order(date: :desc).limit(7)
    @recent_observations = Observation.joins(day: :user)
                                       .where(days: { user_id: current_user.id })
                                       .includes(:day)
                                       .order("days.date DESC")
                                       .limit(3)

    @week_scores = calculate_week_scores(@recent_days)
  end

  private

  def calculate_week_scores(days)
    totals = Hash.new(0)
    days.each do |day|
      scores = day.sphere_scores
      scores = JSON.parse(scores) if scores.is_a?(String)
      next unless scores.is_a?(Hash)
      scores.each { |sphere, count| totals[sphere] += count.to_i }
    end
    totals
  end
end
