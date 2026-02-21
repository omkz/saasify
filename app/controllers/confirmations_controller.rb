class ConfirmationsController < ApplicationController
  allow_unauthenticated_access only: [:show]
  
  def new
    # Form to resend confirmation email
  end

  def create
    @user = User.find_by(email_address: params[:email_address])
    
    if @user && !@user.confirmed?
      UserMailer.confirmation(@user).deliver_later
      redirect_to root_path, notice: "Confirmation email sent."
    else
      redirect_to root_path, alert: "Email not found or already confirmed."
    end
  end

  def show
    @user = User.find_signed(params[:confirmation_token], purpose: :email_confirmation)

    if @user
      @user.update!(confirmed_at: Time.current)
      start_new_session_for(@user) unless authenticated?
      redirect_to root_path, notice: "Email address confirmed! Welcome aboard."
    else
      redirect_to new_confirmation_path, alert: "The confirmation link is invalid or has expired."
    end
  end
end
