class InvitationsController < ApplicationController
  allow_unauthenticated_access only: [:show, :accept]

  # GET /accounts/:account_id/invitations/new
  def new
    @account = Account.find(params[:account_id])
    authorize @account, :update?, policy_class: AccountPolicy
    @invitation = Invitation.new
  end

  # POST /accounts/:account_id/invitations
  def create
    @account = Account.find(params[:account_id])
    authorize @account, :update?, policy_class: AccountPolicy
    @invitation = @account.invitations.new(invitation_params)
    @invitation.invited_by = Current.user

    if @invitation.save
      InvitationMailer.invite(@invitation).deliver_later
      redirect_to account_path(@account), notice: "Invitation sent to #{@invitation.email}."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /invitations/:token
  def show
    @invitation = Invitation.find_by!(token: params[:token])
    if @invitation.accepted?
      redirect_to new_session_path, notice: "This invitation has already been used."
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Invitation not found or expired."
  end

  # POST /invitations/:token
  def accept
    @invitation = Invitation.find_by!(token: params[:token])

    if @invitation.accepted?
      redirect_to new_session_path, notice: "This invitation has already been used."
      return
    end

    if authenticated?
      if @invitation.accept!(Current.user)
        redirect_to root_path, notice: "You've joined #{@invitation.account.name}!"
      else
        redirect_to root_path, alert: "Could not accept invitation."
      end
    else
      # Store token in session to process after login/register
      session[:pending_invitation_token] = @invitation.token
      redirect_to new_registration_path, notice: "Create an account to accept your invitation to #{@invitation.account.name}."
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Invitation not found or expired."
  end

  private

  def invitation_params
    params.expect(invitation: [:email])
  end
end
