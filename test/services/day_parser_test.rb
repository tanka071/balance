require "test_helper"

class DayParserTest < ActiveSupport::TestCase
  test "builds correct prompt with spheres" do
    parser = DayParser.new(client: nil)
    messages = parser.send(:build_messages, "Сходил в зал и почитал книгу", Date.new(2025, 3, 16))

    system_msg = messages.first[:content]
    assert_includes system_msg, "Здоровье"
    assert_includes system_msg, "Работа"
    assert_includes system_msg, "health"
  end

  test "schema includes required fields" do
    parser = DayParser.new(client: nil)
    schema = parser.send(:response_schema)

    properties = schema[:properties]
    assert properties.key?(:entries)
    assert properties.key?(:observations)
    assert properties.key?(:dominant_emotion)
    assert properties.key?(:key_insight)
  end
end
