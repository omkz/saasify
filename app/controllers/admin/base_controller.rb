module Admin
  class BaseController < ApplicationController
    before_action :ensure_admin

    private

    def ensure_admin
      unless authenticated? && Current.user.admin?
        redirect_to root_path, alert: "You are not authorized to access this area."
      end
    end
  end
end
