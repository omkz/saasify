class UserMailer < ApplicationMailer
  def confirmation(user)
    @user = user
    @signed_id = user.signed_id(purpose: :email_confirmation, expires_in: 24.hours)

    mail to: @user.email_address, subject: "Confirm your email address"
  end
end
