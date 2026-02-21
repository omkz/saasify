class Account < ApplicationRecord
  has_many :account_users, dependent: :destroy
  has_many :users, through: :account_users
  has_one :subscription
  has_many :invitations, dependent: :destroy

  def subscribed?
    subscription&.active?
  end

  def active_subscription
    subscription if subscription&.active?
  end

  def member?(user)
    account_users.exists?(user: user)
  end

  def owner?(user)
    account_users.exists?(user: user, role: "owner")
  end
end
