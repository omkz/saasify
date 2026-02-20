puts "Seeding Database..."

AccountUser.destroy_all
Account.destroy_all
User.destroy_all

# Create a primary user (will automatically create their personal account via after_create)
user1 = User.create!(
  email_address: "admin@example.com",
  password: "password"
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
  personal: false
)

# Add members to the shared account
AccountUser.create!(account: team_account, user: user1, role: "owner")
AccountUser.create!(account: team_account, user: user2, role: "member")
puts "Created Shared Account '#{team_account.name}' with User 1 as owner and User 2 as member"

puts "Done!"
