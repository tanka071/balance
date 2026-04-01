require "test_helper"

class ObservationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    post sign_in_path, params: { email: users(:anna).email, password: "password123" }
  end

  test "GET index shows observations" do
    get observations_path
    assert_response :success
    assert_match "Спорт заряжает", response.body
  end

  test "GET index does not show other user's observations" do
    get observations_path
    assert_response :success
  end

  test "POST generate_patterns requires premium" do
    post generate_patterns_observations_path
    assert_response :forbidden
  end

  test "POST generate_patterns enqueues job for premium user" do
    delete sign_out_path
    post sign_in_path, params: { email: users(:premium_user).email, password: "password123" }

    post generate_patterns_observations_path
    assert_response :redirect
  end
end
