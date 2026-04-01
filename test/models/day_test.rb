require "test_helper"

class DayTest < ActiveSupport::TestCase
  test "valid day" do
    day = Day.new(user: users(:anna), date: "2025-04-01")
    assert day.valid?
  end

  test "invalid without date" do
    day = Day.new(user: users(:anna))
    assert_not day.valid?
  end

  test "invalid with duplicate date for same user" do
    day = Day.new(user: users(:anna), date: days(:monday).date)
    assert_not day.valid?
  end

  test "same date allowed for different users" do
    day = Day.new(user: users(:premium_user), date: days(:monday).date)
    assert day.valid?
  end

  test "processing_status enum" do
    day = days(:monday)
    assert day.completed?

    day.pending!
    assert day.pending?
  end

  test "day_of_week auto-set from date" do
    day = Day.create!(user: users(:anna), date: "2025-03-19")
    assert_equal "Среда", day.day_of_week
  end

  test "recalculate_sphere_scores counts entries by sphere" do
    day = days(:monday)
    day.recalculate_sphere_scores!
    scores = day.sphere_scores
    assert_equal 1, scores["health"]
    assert_equal 2, scores["work"]
  end
end
