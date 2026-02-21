class RegistrationsController < ApplicationController
  allow_unauthenticated_access

  def new
    @user = User.new
  end

  def create
    @user = User.new(registration_params)

    if @user.save
      UserMailer.confirmation(@user).deliver_later
      start_new_session_for(@user)
      redirect_to onboarding_path, notice: "Welcome to Saasify! Let's get you set up. Please check your email to confirm your account."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def registration_params
    params.expect(user: [:email_address, :password, :password_confirmation])
  end
end
