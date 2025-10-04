# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs

alias AshVoucherPoc.Accounts.User
alias AshVoucherPoc.Vouchers.Voucher
alias AshVoucherPoc.Comments.Comment

# Clear existing data
IO.puts("Clearing existing data...")
for comment <- Comment.read!() do
  Comment.destroy!(comment)
end

for user <- User.read!() do
  User.destroy!(user)
end

for voucher <- Voucher.read!() do
  Voucher.destroy!(voucher)
end

IO.puts("Creating users...")

user1 =
  User.create!(%{
    email: "alice@example.com",
    name: "Alice Johnson",
    age: 28
  })

user2 =
  User.create!(%{
    email: "bob@example.com",
    name: "Bob Smith",
    age: 35
  })

_user3 =
  User.create!(%{
    email: "charlie@example.com",
    name: "Charlie Brown",
    age: 42
  })

IO.puts("Created #{length(User.read!())} users")

IO.puts("Creating vouchers...")

voucher1 =
  Voucher.create!(%{
    code: "WELCOME10",
    discount_amount: Decimal.new("10.00"),
    discount_type: :percentage,
    valid_from: DateTime.utc_now(),
    valid_until: DateTime.add(DateTime.utc_now(), 30, :day),
    is_active: true,
    max_uses: 100
  })

voucher2 =
  Voucher.create!(%{
    code: "SAVE50",
    discount_amount: Decimal.new("50.00"),
    discount_type: :fixed,
    valid_from: DateTime.utc_now(),
    valid_until: DateTime.add(DateTime.utc_now(), 15, :day),
    is_active: true,
    max_uses: 50
  })

voucher3 =
  Voucher.create!(%{
    code: "SUMMER25",
    discount_amount: Decimal.new("25.00"),
    discount_type: :percentage,
    valid_from: DateTime.utc_now(),
    valid_until: DateTime.add(DateTime.utc_now(), 60, :day),
    is_active: true,
    max_uses: 200
  })

IO.puts("Created #{length(Voucher.read!())} vouchers")

IO.puts("Creating comments (demonstrating polymorphic relationships)...")

# Comments on Users
Comment.create!(%{
  content: "Great customer! Very responsive and professional.",
  commentable_id: user1.id,
  commentable_type: :user,
  author_name: "Support Team"
})

Comment.create!(%{
  content: "Requested custom features. Following up next week.",
  commentable_id: user1.id,
  commentable_type: :user,
  author_name: "Sales Team"
})

Comment.create!(%{
  content: "VIP customer - priority support.",
  commentable_id: user2.id,
  commentable_type: :user,
  author_name: "Admin"
})

# Comments on Vouchers
Comment.create!(%{
  content: "Most popular voucher this month. Consider extending validity.",
  commentable_id: voucher1.id,
  commentable_type: :voucher,
  author_name: "Marketing Team"
})

Comment.create!(%{
  content: "High redemption rate. Monitor for abuse.",
  commentable_id: voucher2.id,
  commentable_type: :voucher,
  author_name: "Fraud Prevention"
})

Comment.create!(%{
  content: "Seasonal campaign voucher. Good performance so far.",
  commentable_id: voucher3.id,
  commentable_type: :voucher,
  author_name: "Campaign Manager"
})

IO.puts("Created #{length(Comment.read!())} comments")

IO.puts("""

Seed data created successfully!

Summary:
- Users: #{length(User.read!())}
- Vouchers: #{length(Voucher.read!())}
- Comments: #{length(Comment.read!())}

Polymorphic relationship demonstration:
- User comments: #{length(Comment.for_user!(%{user_id: user1.id}))} on Alice
- Voucher comments: #{length(Comment.for_voucher!(%{voucher_id: voucher1.id}))} on WELCOME10
""")
