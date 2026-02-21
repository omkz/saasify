class ProfilesController < ApplicationController
  def update
    if Current.user.update(profile_params)
      redirect_to settings_path, notice: "Profile updated successfully."
    else
      redirect_to settings_path, alert: "Failed to update profile: #{Current.user.errors.full_messages.to_sentence}"
    end
  end

  private

  def profile_params
    params.expect(user: [:email_address])
  end
end
