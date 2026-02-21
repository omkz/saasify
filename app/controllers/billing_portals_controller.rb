class BillingPortalsController < ApplicationController
  before_action :ensure_owner

  def create
    session = Stripe::BillingPortal::Session.create({
      customer: Current.account.stripe_customer_id,
      return_url: settings_url,
    })

    redirect_to session.url, allow_other_host: true
  end

  private

  def ensure_owner
    unless Current.account&.owner?(Current.user)
      redirect_to settings_path, alert: "Only account owners can manage billing." and return
    end
  end
end
