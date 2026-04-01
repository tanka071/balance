require "test_helper"

class DaysControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:anna)
    post sign_in_path, params: { email: @user.email, password: "password123" }
  end

  test "GET index shows user's days" do
    get days_path
    assert_response :success
    assert_select "a[href=?]", day_path(days(:monday))
  end

  test "GET index does not show other user's days" do
    get days_path
    assert_response :success
    assert_select "a[href=?]", day_path(days(:premium_day)), count: 0
  end

  test "GET show displays day with entries" do
    get day_path(days(:monday))
    assert_response :success
    assert_match "Сходил в зал", response.body
  end

  test "GET show returns 404 for other user's day" do
    get day_path(days(:premium_day))
    assert_response :not_found
  end

  test "GET new renders free form for free user" do
    get new_day_path
    assert_response :success
    assert_select "select[name*=sphere]"
  end

  test "GET new renders premium form for premium user" do
    delete sign_out_path
    post sign_in_path, params: { email: users(:premium_user).email, password: "password123" }
    get new_day_path
    assert_response :success
    assert_select "textarea[name*=raw_input]"
  end

  test "POST create for free user creates day with entries" do
    assert_difference("Day.count", 1) do
      post days_path, params: {
        day: {
          date: "2025-04-01",
          entries_attributes: {
            "0" => { sphere: "health", task: "Пробежка", feelings: "Бодрость" }
          }
        }
      }
    end
    day = Day.last
    assert_equal 1, day.entries.count
    assert day.completed?
    assert_redirected_to day_path(day)
  end

  test "POST create for premium user creates day and enqueues job" do
    delete sign_out_path
    post sign_in_path, params: { email: users(:premium_user).email, password: "password123" }

    assert_difference("Day.count", 1) do
      post days_path, params: {
        day: { date: "2025-04-01", raw_input: "Позанимался спортом и почитал книгу" }
      }
    end
    day = Day.last
    assert day.pending?
    assert_redirected_to day_path(day)
  end
end
