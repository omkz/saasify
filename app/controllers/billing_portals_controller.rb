class BillingPortalsController < ApplicationController
  def create
    session = Stripe::BillingPortal::Session.create({
      customer: Current.account.stripe_customer_id,
      return_url: settings_url,
    })

    redirect_to session.url, allow_other_host: true
  end
end
