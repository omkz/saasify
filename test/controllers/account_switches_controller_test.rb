require "test_helper"

class AccountSwitchesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as @user
  end

  test "should switch account" do
    account = accounts(:one)
    post account_switches_path(account_id: account.id)
    assert_redirected_to root_path
  end
end
