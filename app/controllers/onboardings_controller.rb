class OnboardingsController < ApplicationController
  def show
    # Welcome / Setup Account Name
  end

  def update
    if Current.account.update(onboarding_params)
      Current.user.update(onboarded_at: Time.current)
      redirect_to root_path, notice: "Welcome! Your account is ready."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def onboarding_params
    params.require(:account).permit(:name)
  end
end
