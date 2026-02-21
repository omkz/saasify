require "test_helper"

class ConfirmationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @user.update!(confirmed_at: nil)
  end

  test "should get show and confirm email with valid token" do
    token = @user.signed_id(purpose: :email_confirmation)
    
    get confirmation_url(confirmation_token: token)
    
    assert_redirected_to root_url
    assert_equal "Email address confirmed! Welcome aboard.", flash[:notice]
    @user.reload
    assert @user.confirmed?
  end

  test "should not confirm email with invalid token" do
    get confirmation_url(confirmation_token: "invalid")
    
    assert_redirected_to new_confirmation_url
    assert_equal "The confirmation link is invalid or has expired.", flash[:alert]
    @user.reload
    assert_not @user.confirmed?
  end

  test "should resend confirmation email" do
    sign_in_as @user
    get new_confirmation_url
    assert_response :success
    
    assert_emails 1 do
      post confirmation_url, params: { email_address: @user.email_address }
    end
    
    assert_redirected_to root_url
    assert_equal "Confirmation email sent.", flash[:notice]
  end
end
