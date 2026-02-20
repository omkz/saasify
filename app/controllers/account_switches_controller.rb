class AccountSwitchesController < ApplicationController
  def create
    account = Current.user.accounts.find(params[:account_id])
    session[:account_id] = account.id
    
    redirect_back_or_to root_path, notice: "Switched to account: #{account.name}"
  rescue ActiveRecord::RecordNotFound
    redirect_back_or_to root_path, alert: "Account not found or access denied."
  end
end
