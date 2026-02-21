class InvitationPolicy < ApplicationPolicy
  def create?
    record.account.owner?(user)
  end

  def accept?
    # Anyone authenticated can accept an invitation they have the token for
    # (The token check is in the controller)
    user.present?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end
end
