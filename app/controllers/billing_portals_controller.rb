class BillingPortalsController < ApplicationController
  before_action :ensure_owner

  def create
    authorize Current.account, :manage_billing?
    session = Stripe::BillingPortal::Session.create({
      customer: Current.account.stripe_customer_id,
      return_url: settings_url,
    })

    redirect_to session.url, allow_other_host: true
  end

  private

  def ensure_owner
    authorize Current.account, :manage_billing?
  end
end
