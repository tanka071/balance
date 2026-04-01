class PeriodPatternsJob < ApplicationJob
  queue_as :default

  def perform(user_id, analyzer: PeriodAnalyzer.new)
    user = User.find(user_id)
    result = analyzer.analyze(user)

    Rails.logger.info("Period patterns for user #{user_id}: #{result['patterns'].map { |p| p['title'] }.join(', ')}")
  rescue => e
    Rails.logger.error("PeriodPatternsJob failed for user #{user_id}: #{e.message}")
  end
end
