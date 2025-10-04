# Ash Voucher POC

A production-ready proof-of-concept demonstrating **Elixir Phoenix** with **Ash Framework** for building robust APIs with CRUD operations and polymorphic relationships.

## 🎯 Features

- ✅ **Complete CRUD Operations** for Users and Vouchers
- ✅ **Polymorphic Relationships** - Comments can belong to both Users and Vouchers
- ✅ **Custom Actions** - Voucher usage tracking
- ✅ **Validations** - Business logic and data integrity
- ✅ **JSON API** - Standards-compliant REST API
- ✅ **Comprehensive Tests** - Unit and integration test coverage
- ✅ **Professional Structure** - Scalable domain-driven architecture

## 🏗️ Architecture

```
lib/ash_voucher_poc/
├── domain.ex                    # Ash Domain (API/Registry)
├── accounts/
│   └── user.ex                  # User Resource
├── vouchers/
│   └── voucher.ex               # Voucher Resource + Custom Actions
└── comments/
    └── comment.ex               # Comment Resource (Polymorphic)
```

### Resources

| Resource | Description | Special Features |
|----------|-------------|------------------|
| **User** | User accounts | Email, name, age |
| **Voucher** | Discount vouchers | Validations, usage tracking, custom `use_voucher` action |
| **Comment** | Polymorphic comments | Can attach to Users OR Vouchers |

## 🚀 Quick Start

### Prerequisites

- Elixir 1.15+
- Phoenix 1.8+
- PostgreSQL 12+

### Setup

```bash
# Install dependencies
mix deps.get

# Start PostgreSQL
brew services start postgresql@16  # macOS
# or
docker run -d --name postgres -e POSTGRES_PASSWORD=postgres -p 5432:5432 postgres:16

# Setup database
mix ecto.create
mix ecto.migrate

# Seed with demo data
mix run priv/repo/seeds.exs

# Start the server
mix phx.server
```

Visit `http://localhost:4000/api`

## 📚 Documentation

- **[SETUP.md](SETUP.md)** - Detailed setup, API documentation, and usage examples
- **[TEST_GUIDE.md](TEST_GUIDE.md)** - Comprehensive testing guide

## 🧪 Testing

```bash
# Run all tests
mix test

# Run with coverage
mix test --cover

# Run specific test file
mix test test/ash_voucher_poc/comments/comment_test.exs

# Run integration tests
mix test test/ash_voucher_poc/integration_test.exs
```

**Test Coverage:**
- User CRUD operations
- Voucher CRUD + custom actions
- Polymorphic comments (creation, queries, cascade deletes)
- Integration workflows
- Validation scenarios

See [TEST_GUIDE.md](TEST_GUIDE.md) for details.

## 🔗 API Endpoints

### Users
```
GET    /api/users          # List all users
GET    /api/users/:id      # Get user
POST   /api/users          # Create user
PATCH  /api/users/:id      # Update user
DELETE /api/users/:id      # Delete user
```

### Vouchers
```
GET    /api/vouchers           # List all vouchers
GET    /api/vouchers/:id       # Get voucher
POST   /api/vouchers           # Create voucher
PATCH  /api/vouchers/:id       # Update voucher
PATCH  /api/vouchers/:id/use   # Use voucher (increment count)
DELETE /api/vouchers/:id       # Delete voucher
```

### Comments (Polymorphic)
```
GET    /api/comments       # List all comments
GET    /api/comments/:id   # Get comment
POST   /api/comments       # Create comment
PATCH  /api/comments/:id   # Update comment
DELETE /api/comments/:id   # Delete comment
```

## 💡 Example Usage

### Create a User
```bash
curl -X POST http://localhost:4000/api/users \
  -H "Content-Type: application/json" \
  -d '{
    "data": {
      "type": "user",
      "attributes": {
        "email": "john@example.com",
        "name": "John Doe",
        "age": 30
      }
    }
  }'
```

### Create a Comment on User (Polymorphic)
```bash
curl -X POST http://localhost:4000/api/comments \
  -H "Content-Type: application/json" \
  -d '{
    "data": {
      "type": "comment",
      "attributes": {
        "content": "Great customer!",
        "commentable_id": "<user-id>",
        "commentable_type": "user",
        "author_name": "Support Team"
      }
    }
  }'
```

### Use a Voucher
```bash
curl -X PATCH http://localhost:4000/api/vouchers/<voucher-id>/use \
  -H "Content-Type: application/json"
```

## 🎓 Key Concepts Demonstrated

### 1. Polymorphic Relationships

Comments can belong to multiple resource types:

```elixir
# Comment on a User
Comment.create!(%{
  commentable_id: user.id,
  commentable_type: :user,
  content: "Comment about user"
})

# Comment on a Voucher
Comment.create!(%{
  commentable_id: voucher.id,
  commentable_type: :voucher,
  content: "Comment about voucher"
})

# Query comments for specific resources
Comment.for_user!(user_id: user_id)
Comment.for_voucher!(voucher_id: voucher_id)
```

### 2. Custom Actions

```elixir
# Increment voucher usage
Voucher.use_voucher!(voucher)
```

### 3. Validations

- Email and name required for users
- Discount amount must be > 0
- Valid until date must be after valid from
- Comments validate referenced entity exists

### 4. Code Interface

Direct programmatic access alongside HTTP API:

```elixir
# In IEx
iex> User.create!(%{email: "test@example.com", name: "Test"})
iex> Voucher.by_code!("WELCOME10")
iex> Comment.for_user!(user_id: user_id)
```

## 📊 Database Schema

```sql
users
  ├── id (uuid, primary key)
  ├── email (string, required)
  ├── name (string, required)
  ├── age (integer, optional)
  ├── inserted_at (timestamp)
  └── updated_at (timestamp)

vouchers
  ├── id (uuid, primary key)
  ├── code (string, required)
  ├── discount_amount (decimal, required)
  ├── discount_type (atom: percentage/fixed, required)
  ├── valid_from (datetime, required)
  ├── valid_until (datetime, required)
  ├── is_active (boolean, default: true)
  ├── max_uses (integer, optional)
  ├── used_count (integer, default: 0)
  ├── inserted_at (timestamp)
  └── updated_at (timestamp)

comments (polymorphic)
  ├── id (uuid, primary key)
  ├── content (string, required)
  ├── commentable_id (uuid, required) ─┐
  ├── commentable_type (atom, required) ├─ Polymorphic
  ├── author_name (string, required)   ─┘
  ├── inserted_at (timestamp)
  └── updated_at (timestamp)
```

## 🏆 Best Practices Implemented

- ✅ Domain-driven design with clear resource boundaries
- ✅ Comprehensive validation at the resource level
- ✅ Type-safe enums using atoms
- ✅ UUIDs for primary keys
- ✅ Timestamps for audit trails
- ✅ Transaction-based test isolation
- ✅ Code interface for programmatic access
- ✅ JSON API compliance
- ✅ Decimal types for currency values
- ✅ Cascade deletes for referential integrity

## 📈 Next Steps for Production

1. **Authentication** - Add AshAuthentication
2. **Authorization** - Implement resource policies
3. **Rate Limiting** - Protect API endpoints
4. **Pagination** - Configure list endpoints
5. **Caching** - Add query result caching
6. **Monitoring** - Error tracking and metrics
7. **API Versioning** - Version management strategy
8. **Documentation** - OpenAPI/Swagger docs

## 🛠️ Tech Stack

- [Elixir](https://elixir-lang.org/) - Functional programming language
- [Phoenix](https://www.phoenixframework.org/) - Web framework
- [Ash Framework](https://hexdocs.pm/ash) - Resource declaration framework
- [AshPostgres](https://hexdocs.pm/ash_postgres) - PostgreSQL data layer
- [AshJsonApi](https://hexdocs.pm/ash_json_api) - JSON API implementation
- [Ecto](https://hexdocs.pm/ecto) - Database wrapper
- [ExUnit](https://hexdocs.pm/ex_unit) - Testing framework

## 📖 Learn More

- [Ash Framework Guide](https://hexdocs.pm/ash/get-started.html)
- [Phoenix Documentation](https://hexdocs.pm/phoenix)
- [Elixir School](https://elixirschool.com/)

## 📝 License

This is a proof-of-concept project for demonstration purposes.
