require "test_helper"

class Admin::DashboardsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @admin.update!(admin: true)
    @user = users(:two) # non-admin
  end

  test "should get show if admin" do
    sign_in_as @admin
    get admin_dashboard_url
    assert_response :success
    assert_select "h1", "Admin Dashboard"
  end

  test "should redirect to root if not admin" do
    sign_in_as @user
    get admin_dashboard_url
    assert_redirected_to root_url
    follow_redirect!
    assert_select "div", /not authorized/
  end

  test "should redirect to login if unauthenticated" do
    get admin_dashboard_url
    assert_redirected_to new_session_url
  end
end
