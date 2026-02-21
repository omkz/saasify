puts "Seeding Database..."

AccountUser.destroy_all
Account.destroy_all
User.destroy_all
Plan.destroy_all

# Create a primary user (will automatically create their personal account via after_create)
user1 = User.create!(
  email_address: "admin@example.com",
  password: "password",
  admin: true
)
puts "Created User 1: #{user1.email_address}"

# Create a secondary user (will automatically create their personal account)
user2 = User.create!(
  email_address: "team_member@example.com",
  password: "password"
)
puts "Created User 2: #{user2.email_address}"

# Create a Shared Team Account where user1 is owner and user2 is member
team_account = Account.create!(
  name: "Acme Corp",
  personal: false,
  stripe_customer_id: "cus_test_seed_123"
)

# Add members to the shared account
AccountUser.create!(account: team_account, user: user1, role: "owner")
AccountUser.create!(account: team_account, user: user2, role: "member")
puts "Created Shared Account '#{team_account.name}' with User 1 as owner and User 2 as member"

# Create Plans (use real Stripe Price IDs in production)
monthly_plan = Plan.create!(
  name: "Monthly",
  stripe_price_id: "price_monthly_placeholder",
  amount: 2900,  # $29.00 in cents
  interval: "month"
)
puts "Created Plan: #{monthly_plan.name} ($#{monthly_plan.amount_in_dollars}/mo)"

yearly_plan = Plan.create!(
  name: "Yearly",
  stripe_price_id: "price_yearly_placeholder",
  amount: 29000,  # $290.00 in cents (save ~$58)
  interval: "year"
)
puts "Created Plan: #{yearly_plan.name} ($#{yearly_plan.amount_in_dollars}/yr)"

puts "Done!"
