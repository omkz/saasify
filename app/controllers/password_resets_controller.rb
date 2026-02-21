class PasswordResetsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token, only: [:edit, :update]

  def new
  end

  def create
    if user = User.find_by(email_address: params[:email_address])
      UserMailer.password_reset(user).deliver_later
    end

    redirect_to new_session_path, notice: "If an account with that email exists, we've sent you password reset instructions."
  end

  def edit
  end

  def update
    if @user.update(password_params)
      redirect_to new_session_path, notice: "Your password has been reset successfully. Please login."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user_by_token
    @user = User.find_signed(params[:token], purpose: :password_reset)
    unless @user
      redirect_to new_password_reset_path, alert: "The password reset link is invalid or has expired."
    end
  end

  def password_params
    params.expect(user: [:password, :password_confirmation])
  end
end
