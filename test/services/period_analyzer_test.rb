require "test_helper"

class PeriodAnalyzerTest < ActiveSupport::TestCase
  test "builds prompt with entries and observations" do
    analyzer = PeriodAnalyzer.new(client: nil)
    user = users(:anna)
    messages = analyzer.send(:build_messages, user)

    user_msg = messages.last[:content]
    assert_includes user_msg, "Сходил в зал"
    assert_includes user_msg, "Спорт заряжает"
  end
end
