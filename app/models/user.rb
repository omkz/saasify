class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :account_users, dependent: :destroy
  has_many :accounts, through: :account_users

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  after_create :create_default_account

  def personal_account
    accounts.find_by(personal: true)
  end

  def onboarded?
    onboarded_at.present?
  end

  def confirmed?
    confirmed_at.present?
  end

  private

  def create_default_account
    account = Account.create!(
      name: "Personal Account",
      personal: true
    )
    
    account_users.create!(
      account: account,
      role: "owner"
    )
  end
end
