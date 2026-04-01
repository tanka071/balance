class ObservationsController < ApplicationController
  before_action :require_authentication

  def index
    @observations = Observation.joins(day: :user)
                               .where(days: { user_id: current_user.id })
                               .includes(:day)
                               .order("days.date DESC, observations.created_at ASC")
  end

  def generate_patterns
    unless current_user.premium?
      head :forbidden
      return
    end

    PeriodPatternsJob.perform_later(current_user.id)
    redirect_to observations_path, notice: t("observations.patterns_generating")
  end
end
