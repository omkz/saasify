class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :set_current_account, if: -> { authenticated? }

  private

  def set_current_account
    if session[:account_id]
      Current.account = Current.user.accounts.find_by(id: session[:account_id])
    end

    # Fallback to personal account if no session is set or if the session account is invalid/not found
    Current.account ||= Current.user.personal_account
  end
end
