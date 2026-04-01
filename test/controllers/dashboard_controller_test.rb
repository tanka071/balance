require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "redirects to sign in when not authenticated" do
    get root_path
    assert_redirected_to sign_in_path
  end

  test "GET show renders dashboard for signed in user" do
    post sign_in_path, params: { email: users(:anna).email, password: "password123" }
    get root_path
    assert_response :success
    assert_select "h1", I18n.t("dashboard.title")
  end

  test "shows mini wheel and recent observations" do
    post sign_in_path, params: { email: users(:anna).email, password: "password123" }
    get root_path
    assert_response :success
    assert_select "[data-controller='wheel']"
  end
end
