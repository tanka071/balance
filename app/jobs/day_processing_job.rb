class DayProcessingJob < ApplicationJob
  queue_as :default

  def perform(day_id)
    # Will be implemented in Task 8
  end
end
