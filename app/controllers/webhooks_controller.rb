class WebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token
  skip_before_action :require_authentication

  def create
    payload = request.body.read
    sig_header = request.env["HTTP_STRIPE_SIGNATURE"]
    webhook_secret = Rails.application.credentials.dig(:stripe, :webhook_secret)

    begin
      event = Stripe::Webhook.construct_event(payload, sig_header, webhook_secret)
    rescue JSON::ParserError => e
      render json: { error: "Invalid payload" }, status: :bad_request and return
    rescue Stripe::SignatureVerificationError => e
      render json: { error: "Invalid signature" }, status: :bad_request and return
    end

    case event["type"]
    when "checkout.session.completed"
      handle_checkout_session_completed(event["data"]["object"])
    when "customer.subscription.updated"
      handle_subscription_updated(event["data"]["object"])
    when "customer.subscription.deleted"
      handle_subscription_deleted(event["data"]["object"])
    end

    render json: { received: true }
  end

  private

  def handle_checkout_session_completed(session)
    account_id = session.dig("metadata", "account_id")
    plan_id = session.dig("metadata", "plan_id")
    stripe_subscription_id = session["subscription"]

    account = Account.find_by(id: account_id)
    plan = Plan.find_by(id: plan_id)
    return unless account && plan

    stripe_sub = Stripe::Subscription.retrieve(stripe_subscription_id)

    account.create_subscription!(
      plan: plan,
      stripe_subscription_id: stripe_subscription_id,
      status: stripe_sub["status"],
      current_period_end: Time.at(stripe_sub["current_period_end"])
    )
  rescue ActiveRecord::RecordNotUnique
    # Subscription already exists, update instead
    sub = account.subscription
    sub&.update!(
      stripe_subscription_id: stripe_subscription_id,
      status: stripe_sub["status"],
      current_period_end: Time.at(stripe_sub["current_period_end"])
    )
  end

  def handle_subscription_updated(stripe_sub)
    sub = Subscription.find_by(stripe_subscription_id: stripe_sub["id"])
    return unless sub

    sub.update!(
      status: stripe_sub["status"],
      current_period_end: Time.at(stripe_sub["current_period_end"])
    )
  end

  def handle_subscription_deleted(stripe_sub)
    sub = Subscription.find_by(stripe_subscription_id: stripe_sub["id"])
    sub&.update!(status: "canceled")
  end
end
