class DayProcessingJob < ApplicationJob
  queue_as :default

  def perform(day_id, parser: DayParser.new)
    day = Day.find(day_id)
    day.processing!

    parsed = parser.parse(day.raw_input, day.date)

    Day.transaction do
      day.entries.destroy_all
      day.observations.destroy_all

      parsed["entries"].each do |entry_data|
        day.entries.create!(
          sphere: entry_data["sphere"],
          task: entry_data["task"],
          feelings: entry_data["feelings"],
          notes: entry_data["notes"]
        )
      end

      parsed["observations"].each do |obs_data|
        day.observations.create!(
          title: obs_data["title"],
          detail: obs_data["detail"]
        )
      end

      day.update!(
        dominant_emotion: parsed["dominant_emotion"],
        key_insight: parsed["key_insight"],
        processing_status: :completed
      )

      day.recalculate_sphere_scores!
    end
  rescue => e
    day&.failed!
    Rails.logger.error("DayProcessingJob failed for day #{day_id}: #{e.message}")
  end
end
