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
    @account = Account.find(params[:id])
    authorize @account
    @members = @account.account_users.includes(:user)
    @invitations = @account.invitations.pending
  end

  private

  def account_params
    params.expect(account: [:name])
  end
end
