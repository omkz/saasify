module Admin
  class DashboardsController < BaseController
    def show
      @stats = {
        users_count: User.count,
        accounts_count: Account.count,
        subscriptions_count: Subscription.active.count,
        total_revenue_cents: Plan.joins(:subscriptions).merge(Subscription.active).sum(:amount)
      }
    end
  end
end
