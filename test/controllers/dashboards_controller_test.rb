require "test_helper"

class DashboardsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as @user
  end

  test "should get show" do
    get root_path
    assert_response :success
  end

  test "redirects to login when not authenticated" do
    sign_out
    get root_path
    assert_redirected_to new_session_path
  end
end
