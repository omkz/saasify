class Subscription < ApplicationRecord
  belongs_to :account
  belongs_to :plan

  STATUSES = %w[active trialing past_due canceled incomplete unpaid].freeze

  scope :active, -> { where(status: %w[active trialing]) }

  validates :status, inclusion: { in: STATUSES }, allow_nil: true

  def active?
    status.in?(%w[active trialing])
  end

  def canceled?
    status == "canceled"
  end

  def past_due?
    status == "past_due"
  end
end
