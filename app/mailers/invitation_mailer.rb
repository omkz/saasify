class InvitationMailer < ApplicationMailer
  def invite(invitation)
    @invitation = invitation
    @account = invitation.account
    @invited_by = invitation.invited_by
    @accept_url = accept_invitation_url(@invitation.token)

    mail(
      to: @invitation.email,
      subject: "#{@invited_by.email_address} invited you to join #{@account.name} on Saasify"
    )
  end
end
