require "test_helper"

class OnboardingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @user.update!(onboarded_at: nil)
  end

  test "should get onboarding page" do
    sign_in_as @user
    get onboarding_url
    assert_response :success
    assert_select "h2", "Welcome to the family!"
  end

  test "should complete onboarding and redirect to root" do
    sign_in_as @user
    
    patch onboarding_url, params: { account: { name: "My New Team" } }
    
    assert_redirected_to root_url
    @user.reload
    assert @user.onboarded?
    assert_equal "My New Team", @user.personal_account.name
  end
end
