require "test_helper"

class SpherableTest < ActiveSupport::TestCase
  test "SPHERES contains all 8 spheres" do
    assert_equal 8, Sphereable::SPHERES.size
    assert_includes Sphereable::SPHERES.keys, :health
    assert_includes Sphereable::SPHERES.keys, :work
    assert_includes Sphereable::SPHERES.keys, :finance
    assert_includes Sphereable::SPHERES.keys, :family
    assert_includes Sphereable::SPHERES.keys, :relationships
    assert_includes Sphereable::SPHERES.keys, :growth
    assert_includes Sphereable::SPHERES.keys, :household
    assert_includes Sphereable::SPHERES.keys, :leisure
  end

  test "each sphere has name, color, accent_color, description" do
    Sphereable::SPHERES.each do |key, sphere|
      assert sphere[:name].present?, "#{key} missing name"
      assert sphere[:color].present?, "#{key} missing color"
      assert sphere[:accent_color].present?, "#{key} missing accent_color"
      assert sphere[:description].present?, "#{key} missing description"
    end
  end

  test "sphere_keys returns all keys as strings" do
    keys = Sphereable.sphere_keys
    assert_equal 8, keys.size
    assert_includes keys, "health"
  end
end
