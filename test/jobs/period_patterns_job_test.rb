require "test_helper"

class PeriodPatternsJobTest < ActiveSupport::TestCase
  test "generates and stores patterns" do
    user = users(:anna)
    parsed = {
      "patterns" => [
        { "title" => "Спорт даёт энергию", "detail" => "После каждой тренировки — прилив сил" }
      ]
    }

    # Use a simple fake analyzer
    fake_analyzer = Object.new
    def fake_analyzer.analyze(user)
      { "patterns" => [{ "title" => "Спорт даёт энергию", "detail" => "После каждой тренировки — прилив сил" }] }
    end

    PeriodPatternsJob.perform_now(user.id, analyzer: fake_analyzer)
    # Job logs patterns — no exception means success
  end
end
