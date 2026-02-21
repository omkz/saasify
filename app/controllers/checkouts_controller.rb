class CheckoutsController < ApplicationController
  def create
    plan = Plan.find(params[:plan_id])

    # Create or retrieve Stripe customer for this account
    if Current.account.stripe_customer_id.blank?
      customer = Stripe::Customer.create(
        email: Current.user.email_address,
        name: Current.account.name,
        metadata: { account_id: Current.account.id }
      )
      Current.account.update!(stripe_customer_id: customer.id)
    end

    session_params = {
      customer: Current.account.stripe_customer_id,
      mode: "subscription",
      line_items: [ { price: plan.stripe_price_id, quantity: 1 } ],
      success_url: success_checkouts_url(session_id: "{CHECKOUT_SESSION_ID}"),
      cancel_url: cancel_checkouts_url,
      metadata: {
        account_id: Current.account.id,
        plan_id: plan.id
      }
    }

    checkout_session = Stripe::Checkout::Session.create(session_params)
    redirect_to checkout_session.url, allow_other_host: true

  rescue Stripe::StripeError => e
    redirect_to plans_path, alert: "Terjadi kesalahan: #{e.message}"
  end

  def success
    @session_id = params[:session_id]
  end

  def cancel
    redirect_to plans_path, notice: "Checkout dibatalkan. Silakan pilih plan lain."
  end
end
