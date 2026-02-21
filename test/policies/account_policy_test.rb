require "test_helper"

class AccountPolicyTest < ActiveSupport::TestCase
  setup do
    @owner = users(:one)
    @member = users(:two)
    @other = User.create!(email_address: "other@example.com", password: "password")
    @account = accounts(:one)
    
    # Ensure owner role
    @account.account_users.find_by!(user: @owner).update!(role: "owner")
    # Ensure member role
    @account.account_users.create!(user: @member, role: "member")
  end

  test "owner can show, update, and manage billing" do
    policy = AccountPolicy.new(@owner, @account)
    assert policy.show?
    assert policy.update?
    assert policy.manage_billing?
  end

  test "member can show but not update or manage billing" do
    policy = AccountPolicy.new(@member, @account)
    assert policy.show?
    assert_not policy.update?
    assert_not policy.manage_billing?
  end

  test "other user cannot show, update, or manage billing" do
    policy = AccountPolicy.new(@other, @account)
    assert_not policy.show?
    assert_not policy.update?
    assert_not policy.manage_billing?
  end
end
