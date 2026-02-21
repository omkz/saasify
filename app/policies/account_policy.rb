class AccountPolicy < ApplicationPolicy
  def show?
    record.member?(user)
  end

  def update?
    record.owner?(user)
  end

  def manage_billing?
    record.owner?(user)
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      user.accounts
    end
  end
end
