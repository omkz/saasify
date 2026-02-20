require "test_helper"

class AccountSwitchesControllerTest < ActionDispatch::IntegrationTest
  test "should get create" do
    get account_switches_create_url
    assert_response :success
  end
end
