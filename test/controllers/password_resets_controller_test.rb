require "test_helper"

class PasswordResetsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
  end

  test "should get new" do
    get new_password_reset_url
    assert_response :success
  end

  test "should send password reset email" do
    assert_emails 1 do
      post password_resets_url, params: { email_address: @user.email_address }
    end
    assert_redirected_to new_session_url
    assert_equal "If an account with that email exists, we've sent you password reset instructions.", flash[:notice]
  end

  test "should get edit with valid token" do
    token = @user.signed_id(purpose: :password_reset, expires_in: 2.hours)
    get edit_password_reset_url(token: token)
    assert_response :success
  end

  test "should not get edit with invalid token" do
    get edit_password_reset_url(token: "invalid")
    assert_redirected_to new_password_reset_url
    assert_equal "The password reset link is invalid or has expired.", flash[:alert]
  end

  test "should update password with valid token" do
    token = @user.signed_id(purpose: :password_reset, expires_in: 2.hours)
    
    assert_changes -> { @user.reload.password_digest } do
      patch password_reset_url(token: token), params: { 
        user: { 
          password: "newpassword123", 
          password_confirmation: "newpassword123" 
        } 
      }
    end
    
    assert_redirected_to new_session_url
    assert_equal "Your password has been reset successfully. Please login.", flash[:notice]
  end

  test "should not update password with invalid confirmation" do
    token = @user.signed_id(purpose: :password_reset, expires_in: 2.hours)
    
    patch password_reset_url(token: token), params: { 
      user: { 
        password: "newpassword123", 
        password_confirmation: "wrong" 
      } 
    }
    
    assert_response :unprocessable_entity
    assert_select "div", text: /Password confirmation doesn't match Password/
  end
end
