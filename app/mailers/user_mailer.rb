class UserMailer < ApplicationMailer
  def confirmation(user)
    @user = user
    @signed_id = user.signed_id(purpose: :email_confirmation, expires_in: 24.hours)

    mail to: @user.email_address, subject: "Confirm your email address"
  end

  def password_reset(user)
    @user = user
    @signed_id = user.signed_id(purpose: :password_reset, expires_in: 2.hours)

    mail to: @user.email_address, subject: "Reset your password"
  end
end
