require "test_helper"

class WheelControllerTest < ActionDispatch::IntegrationTest
  setup do
    post sign_in_path, params: { email: users(:anna).email, password: "password123" }
  end

  test "GET show renders wheel page" do
    get wheel_path
    assert_response :success
    assert_select "[data-controller='wheel']"
  end

  test "GET show with date param renders specific day" do
    get wheel_path, params: { date: "2025-03-16" }
    assert_response :success
  end

  test "GET show with turbo frame renders frame only" do
    get wheel_path, params: { date: "2025-03-16" }, headers: { "Turbo-Frame" => "wheel_frame" }
    assert_response :success
  end
end
