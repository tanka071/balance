require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "GET sign_up renders form" do
    get sign_up_path
    assert_response :success
  end

  test "POST sign_up with valid params creates user and signs in" do
    assert_difference("User.count", 1) do
      post sign_up_path, params: { user: { email: "new@example.com", name: "Новый", password: "password123", password_confirmation: "password123" } }
    end
    assert_redirected_to root_path
  end

  test "POST sign_up with invalid params re-renders form" do
    assert_no_difference("User.count") do
      post sign_up_path, params: { user: { email: "", name: "", password: "short" } }
    end
    assert_response :unprocessable_entity
  end
end
