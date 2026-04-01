require "test_helper"

class EntryTest < ActiveSupport::TestCase
  test "valid entry" do
    entry = Entry.new(day: days(:monday), sphere: :health, task: "Пробежка")
    assert entry.valid?
  end

  test "invalid without task" do
    entry = Entry.new(day: days(:monday), sphere: :health)
    assert_not entry.valid?
  end

  test "invalid without sphere" do
    entry = Entry.new(day: days(:monday), task: "Пробежка")
    assert_not entry.valid?
  end

  test "sphere enum maps correctly" do
    entry = entries(:gym)
    assert entry.health?

    entry2 = entries(:work_meeting)
    assert entry2.work?
  end
end
