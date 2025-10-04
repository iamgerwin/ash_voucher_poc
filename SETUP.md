# Ash Voucher POC - Setup and Usage Guide

## Overview

This is a proof-of-concept (POC) Phoenix application built with the Ash Framework demonstrating:
- CRUD operations for User and Voucher resources
- Polymorphic relationships through Comments (comments can belong to both Users and Vouchers)
- JSON API implementation
- Professional project structure

## Prerequisites

- Elixir 1.15 or later
- PostgreSQL 12 or later
- Phoenix 1.8+

## Project Structure

```
lib/
├── ash_voucher_poc/
│   ├── domain.ex                    # Ash Domain configuration
│   ├── accounts/
│   │   └── user.ex                  # User resource with CRUD
│   ├── vouchers/
│   │   └── voucher.ex               # Voucher resource with CRUD + custom actions
│   └── comments/
│       └── comment.ex               # Comment resource (polymorphic)
└── ash_voucher_poc_web/
    └── router.ex                    # Phoenix router with JSON API
```

## Setup Instructions

### 1. Install Dependencies

```bash
mix deps.get
```

### 2. Start PostgreSQL

Make sure PostgreSQL is running on your system:

```bash
# macOS (Homebrew)
brew services start postgresql@16

# or using Docker
docker run -d \
  --name postgres \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_USER=postgres \
  -p 5432:5432 \
  postgres:16
```

### 3. Create and Migrate Database

```bash
mix ecto.create
mix ecto.migrate
```

### 4. Seed the Database

```bash
mix run priv/repo/seeds.exs
```

### 5. Start the Server

```bash
mix phx.server
```

The API will be available at `http://localhost:4000/api`

## API Endpoints

### Users

- `GET /api/users` - List all users
- `GET /api/users/:id` - Get a specific user
- `POST /api/users` - Create a new user
- `PATCH /api/users/:id` - Update a user
- `DELETE /api/users/:id` - Delete a user

**Example User JSON:**
```json
{
  "data": {
    "type": "user",
    "attributes": {
      "email": "john@example.com",
      "name": "John Doe",
      "age": 30
    }
  }
}
```

### Vouchers

- `GET /api/vouchers` - List all vouchers
- `GET /api/vouchers/:id` - Get a specific voucher
- `POST /api/vouchers` - Create a new voucher
- `PATCH /api/vouchers/:id` - Update a voucher
- `DELETE /api/vouchers/:id` - Delete a voucher
- `PATCH /api/vouchers/:id/use` - Increment usage count (custom action)

**Example Voucher JSON:**
```json
{
  "data": {
    "type": "voucher",
    "attributes": {
      "code": "SAVE20",
      "discount_amount": "20.00",
      "discount_type": "percentage",
      "valid_from": "2025-01-01T00:00:00Z",
      "valid_until": "2025-12-31T23:59:59Z",
      "is_active": true,
      "max_uses": 100
    }
  }
}
```

### Comments (Polymorphic)

- `GET /api/comments` - List all comments
- `GET /api/comments/:id` - Get a specific comment
- `POST /api/comments` - Create a new comment
- `PATCH /api/comments/:id` - Update a comment
- `DELETE /api/comments/:id` - Delete a comment

**Example Comment JSON (on User):**
```json
{
  "data": {
    "type": "comment",
    "attributes": {
      "content": "Great customer service!",
      "commentable_id": "uuid-of-user",
      "commentable_type": "user",
      "author_name": "Support Team"
    }
  }
}
```

**Example Comment JSON (on Voucher):**
```json
{
  "data": {
    "type": "comment",
    "attributes": {
      "content": "Popular voucher - extend validity",
      "commentable_id": "uuid-of-voucher",
      "commentable_type": "voucher",
      "author_name": "Marketing"
    }
  }
}
```

## Key Features Demonstrated

### 1. CRUD Operations

All resources support full CRUD operations through the JSON API endpoints.

### 2. Polymorphic Relationships

The `Comment` resource demonstrates polymorphic associations:
- A comment can belong to either a User or a Voucher
- Uses `commentable_id` (UUID) and `commentable_type` (atom: `:user` or `:voucher`)
- Includes validation to ensure the referenced entity exists

### 3. Custom Actions

The Voucher resource includes a custom `use_voucher` action that increments the usage count:

```elixir
# In IEx or code:
Voucher.use_voucher!(voucher)

# Via API:
# PATCH /api/vouchers/:id/use
```

### 4. Validations

- **User**: Email and name are required
- **Voucher**:
  - Discount amount must be greater than 0
  - Valid until must be after valid from
  - Discount type must be either `:percentage` or `:fixed`
- **Comment**:
  - Validates that the commentable entity exists
  - Commentable type must be either `:user` or `:voucher`

### 5. Code Interface

All resources expose a code interface for programmatic access:

```elixir
# Users
User.create!(%{email: "test@example.com", name: "Test User", age: 25})
User.read!()
User.by_id!(user_id)
User.update!(user, %{age: 26})
User.destroy!(user)

# Vouchers
Voucher.create!(%{code: "CODE", discount_amount: Decimal.new("10"), ...})
Voucher.by_code!("WELCOME10")
Voucher.use_voucher!(voucher)

# Comments (demonstrating polymorphic queries)
Comment.for_user!(user_id: user_id)
Comment.for_voucher!(voucher_id: voucher_id)
```

## Testing the Polymorphic Relationship

After seeding the database, you can test the polymorphic relationship:

```bash
# In IEx
iex -S mix

# Get all comments for a specific user
alias AshVoucherPoc.Accounts.User
alias AshVoucherPoc.Comments.Comment

user = User.by_id!("user-uuid-here")
user_comments = Comment.for_user!(user_id: user.id)

# Get all comments for a specific voucher
alias AshVoucherPoc.Vouchers.Voucher

voucher = Voucher.by_code!("WELCOME10")
voucher_comments = Comment.for_voucher!(voucher_id: voucher.id)

# Create a comment on a user
Comment.create!(%{
  content: "Test comment",
  commentable_id: user.id,
  commentable_type: :user,
  author_name: "Test"
})
```

## Architecture Highlights

### Professional Structure

- **Domain-Driven Design**: Resources organized by domain (Accounts, Vouchers, Comments)
- **Separation of Concerns**: Business logic in resources, routing in Phoenix
- **Type Safety**: Binary UUIDs, atom enums, decimal for currency
- **Validation Layer**: Built-in Ash validations with custom logic

### Scalability Features

- **AshPostgres Data Layer**: Efficient database queries with automatic optimization
- **JSON API Standard**: Standardized API format for client consistency
- **Code Interface**: Direct programmatic access alongside HTTP API
- **Migration Management**: Ash-generated migrations for schema changes

## Development Tips

### Interactive Console

```bash
iex -S mix
```

### Generate New Migrations

After modifying resources:

```bash
mix ash_postgres.generate_migrations --name description_of_changes
```

### Reset Database

```bash
mix ecto.reset
```

This will drop, create, migrate, and seed the database.

## Next Steps for Production

1. **Authentication**: Add AshAuthentication for user auth
2. **Authorization**: Implement policies for resource access control
3. **Rate Limiting**: Add API rate limiting
4. **Pagination**: Configure pagination for list endpoints
5. **Testing**: Add comprehensive test coverage
6. **Monitoring**: Set up error tracking and performance monitoring
7. **API Versioning**: Implement API versioning strategy

## Resources

- [Ash Framework Documentation](https://hexdocs.pm/ash)
- [AshPostgres](https://hexdocs.pm/ash_postgres)
- [AshJsonApi](https://hexdocs.pm/ash_json_api)
- [Phoenix Framework](https://phoenixframework.org)
