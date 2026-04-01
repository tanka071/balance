require "test_helper"

class ObservationTest < ActiveSupport::TestCase
  test "valid observation" do
    obs = Observation.new(day: days(:monday), title: "Инсайт")
    assert obs.valid?
  end

  test "invalid without title" do
    obs = Observation.new(day: days(:monday))
    assert_not obs.valid?
  end
end
