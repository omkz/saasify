class Plan < ApplicationRecord
  has_many :subscriptions

  validates :name, presence: true
  validates :stripe_price_id, presence: true
  validates :amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :interval, presence: true, inclusion: { in: %w[month year] }

  def amount_in_dollars
    amount / 100.0
  end

  def monthly_equivalent
    return amount_in_dollars if interval == "month"
    (amount_in_dollars / 12).round(2)
  end
end
