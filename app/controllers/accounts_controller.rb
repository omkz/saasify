class AccountsController < ApplicationController
  def new
    @account = Account.new
  end

  def create
    @account = Account.new(account_params)
    @account.personal = false

    if @account.save
      AccountUser.create!(account: @account, user: Current.user, role: "owner")
      session[:account_id] = @account.id
      redirect_to account_path(@account), notice: "Team account \"#{@account.name}\" created!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @account = Current.user.accounts.find(params[:id])
    @members = @account.account_users.includes(:user)
    @invitations = @account.invitations.pending
    @is_owner = @account.account_users.find_by(user: Current.user)&.role == "owner"
  end

  private

  def account_params
    params.expect(account: [:name])
  end
end
