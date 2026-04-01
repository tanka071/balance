require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:anna)
  end

  test "GET sign_in renders form" do
    get sign_in_path
    assert_response :success
  end

  test "POST sign_in with valid credentials signs in and redirects" do
    post sign_in_path, params: { email: @user.email, password: "password123" }
    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
  end

  test "POST sign_in with invalid credentials re-renders form" do
    post sign_in_path, params: { email: @user.email, password: "wrong" }
    assert_response :unprocessable_entity
  end

  test "DELETE sign_out clears session" do
    post sign_in_path, params: { email: @user.email, password: "password123" }
    delete sign_out_path
    assert_redirected_to sign_in_path
  end
end
