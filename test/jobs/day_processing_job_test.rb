require "test_helper"

class DayProcessingJobTest < ActiveSupport::TestCase
  class FakeParser
    attr_reader :called_with

    def initialize(result)
      @result = result
    end

    def parse(raw_input, date)
      @called_with = [raw_input, date]
      @result
    end
  end

  class FailingParser
    def parse(_, _)
      raise StandardError, "API error"
    end
  end

  test "processes day and creates entries and observations" do
    day = days(:premium_day)
    parsed = {
      "entries" => [
        { "sphere" => "health", "task" => "Позанимался спортом", "feelings" => "Бодрость", "notes" => "" },
        { "sphere" => "growth", "task" => "Почитал книгу", "feelings" => "Интерес", "notes" => "" }
      ],
      "observations" => [
        { "title" => "Баланс тела и ума", "detail" => "Спорт и чтение — хорошая комбинация" }
      ],
      "dominant_emotion" => "Спокойствие",
      "key_insight" => "День начался с тела и закончился умом"
    }

    fake_parser = FakeParser.new(parsed)

    DayProcessingJob.perform_now(day.id, parser: fake_parser)

    day.reload
    assert day.completed?
    assert_equal 2, day.entries.count
    assert_equal 1, day.observations.count
    assert_equal "Спокойствие", day.dominant_emotion
    assert_equal "День начался с тела и закончился умом", day.key_insight
    assert_equal [day.raw_input, day.date], fake_parser.called_with
  end

  test "sets status to failed on error" do
    day = days(:premium_day)

    DayProcessingJob.perform_now(day.id, parser: FailingParser.new)

    day.reload
    assert day.failed?
  end
end
