require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "valid user" do
    user = User.new(email: "test@example.com", name: "Тест", password: "password123", password_confirmation: "password123")
    assert user.valid?
  end

  test "invalid without email" do
    user = User.new(name: "Тест", password: "password123")
    assert_not user.valid?
    assert user.errors[:email].any?
  end

  test "invalid with duplicate email" do
    User.create!(email: "dup@example.com", name: "One", password: "password123", password_confirmation: "password123")
    user = User.new(email: "dup@example.com", name: "Two", password: "password123", password_confirmation: "password123")
    assert_not user.valid?
  end

  test "invalid without name" do
    user = User.new(email: "test@example.com", password: "password123")
    assert_not user.valid?
  end

  test "password must be at least 8 characters" do
    user = User.new(email: "test@example.com", name: "Тест", password: "short", password_confirmation: "short")
    assert_not user.valid?
  end

  test "plan defaults to free" do
    user = User.create!(email: "new@example.com", name: "Тест", password: "password123", password_confirmation: "password123")
    assert user.free?
  end

  test "plan enum works" do
    user = users(:premium_user)
    assert user.premium?
  end
end
