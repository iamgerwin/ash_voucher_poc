# Test Guide

This guide explains the test structure and how to run tests for the Ash Voucher POC.

## Test Structure

```
test/
├── ash_voucher_poc/
│   ├── accounts/
│   │   └── user_test.exs              # User CRUD tests
│   ├── vouchers/
│   │   └── voucher_test.exs           # Voucher CRUD + custom action tests
│   ├── comments/
│   │   └── comment_test.exs           # Comment + polymorphic tests
│   └── integration_test.exs           # End-to-end integration tests
└── support/
    └── data_case.ex                   # Test case template with DB setup
```

## Running Tests

### Prerequisites

Ensure PostgreSQL is running:

```bash
# macOS (Homebrew)
brew services start postgresql@16

# or Docker
docker run -d --name postgres -e POSTGRES_PASSWORD=postgres -p 5432:5432 postgres:16
```

### Run All Tests

```bash
mix test
```

### Run Specific Test File

```bash
# User tests
mix test test/ash_voucher_poc/accounts/user_test.exs

# Voucher tests
mix test test/ash_voucher_poc/vouchers/voucher_test.exs

# Comment tests (polymorphic)
mix test test/ash_voucher_poc/comments/comment_test.exs

# Integration tests
mix test test/ash_voucher_poc/integration_test.exs
```

### Run Specific Test

```bash
# Run a specific test by line number
mix test test/ash_voucher_poc/accounts/user_test.exs:12

# Run tests matching a pattern
mix test --only describe:"create/1"
```

### Run with Coverage

```bash
mix test --cover
```

### Run with Verbose Output

```bash
mix test --trace
```

## Test Categories

### 1. User Tests (`user_test.exs`)

Tests for CRUD operations on the User resource:

- **Create**: Valid creation, required fields validation, optional fields
- **Read**: List all, empty list, find by ID
- **Update**: Update attributes, email updates
- **Delete**: Successful deletion
- **Timestamps**: Automatic timestamp generation

**Example:**
```bash
mix test test/ash_voucher_poc/accounts/user_test.exs
```

### 2. Voucher Tests (`voucher_test.exs`)

Tests for Voucher resource including validations and custom actions:

- **Create**: Valid vouchers, required fields, date validation, discount validation
- **Read**: List all, find by ID, find by code
- **Update**: Modify attributes
- **Custom Actions**: `use_voucher` incrementing usage count
- **Validations**:
  - Discount amount > 0
  - Valid until > Valid from
  - Discount type constraints
- **Delete**: Successful deletion

**Example:**
```bash
mix test test/ash_voucher_poc/vouchers/voucher_test.exs
```

### 3. Comment Tests (`comment_test.exs`)

Tests for polymorphic Comment resource:

- **Polymorphic Creation**:
  - Comments on Users
  - Comments on Vouchers
- **Validations**:
  - Required fields
  - Referenced entity existence
  - Commentable type constraints
- **Polymorphic Queries**:
  - `for_user`: Filter comments by user
  - `for_voucher`: Filter comments by voucher
- **Cascade Delete**:
  - Deleting user deletes its comments
  - Deleting voucher deletes its comments
- **Update & Delete**: CRUD operations

**Key Test Cases:**
```elixir
# Creating comments on different resource types
test "creates a comment on a user"
test "creates a comment on a voucher"

# Polymorphic queries
test "returns only comments for a specific user"
test "returns only comments for a specific voucher"

# Cascade deletion
test "deleting a user deletes its comments"
test "deleting a voucher deletes its comments"
```

**Example:**
```bash
mix test test/ash_voucher_poc/comments/comment_test.exs
```

### 4. Integration Tests (`integration_test.exs`)

End-to-end workflow tests demonstrating real-world scenarios:

- **Complete User Workflow**: Create → Add Comments → Query → Delete
- **Voucher Usage Tracking**: Create → Use Multiple Times → Track Count
- **Polymorphic Relationships**: Comments across different resource types
- **Complex Validations**: Date ranges, discount amounts
- **Full CRUD Lifecycle**: Create → Read → Update → Delete

**Key Scenarios:**
```elixir
# User workflow with polymorphic comments
test "creates user, adds comments, queries comments, deletes user"

# Voucher usage and tracking
test "creates voucher, uses it multiple times, tracks usage"

# Cross-resource polymorphic relationships
test "creates comments on both users and vouchers, queries them separately"

# Complete lifecycle
test "complete CRUD operations on all resources"
```

**Example:**
```bash
mix test test/ash_voucher_poc/integration_test.exs
```

## Test Data Management

Tests use Ecto SQL Sandbox for transaction-based isolation:

- Each test runs in a transaction
- Database changes are rolled back after each test
- Tests can run in parallel (with `async: true`)
- No need for manual cleanup

## Writing New Tests

### Basic Template

```elixir
defmodule AshVoucherPoc.YourResourceTest do
  use AshVoucherPoc.DataCase

  alias AshVoucherPoc.YourResource

  describe "action_name/arity" do
    test "does something specific" do
      # Setup
      attrs = %{field: "value"}

      # Execute
      assert {:ok, result} = YourResource.action_name(attrs)

      # Assert
      assert result.field == "value"
    end
  end
end
```

### Testing Polymorphic Relationships

```elixir
setup do
  user = User.create!(%{email: "test@example.com", name: "Test"})
  voucher = Voucher.create!(%{code: "TEST", ...})
  %{user: user, voucher: voucher}
end

test "comment belongs to user", %{user: user} do
  comment = Comment.create!(%{
    commentable_id: user.id,
    commentable_type: :user,
    ...
  })

  {:ok, comments} = Comment.for_user(user_id: user.id)
  assert length(comments) == 1
end
```

## Continuous Integration

### GitHub Actions Example

```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest

    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_PASSWORD: postgres
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 5432:5432

    steps:
      - uses: actions/checkout@v3
      - uses: erlef/setup-beam@v1
        with:
          elixir-version: '1.15'
          otp-version: '26'
      - run: mix deps.get
      - run: mix ecto.create
      - run: mix ecto.migrate
      - run: mix test
```

## Test Coverage

Check test coverage:

```bash
mix test --cover
```

View detailed coverage report:

```bash
mix test --cover
open cover/excoveralls.html  # if using excoveralls
```

## Debugging Tests

### Using IEx in Tests

```elixir
test "debugging example" do
  require IEx; IEx.pry
  # Test code here
end
```

Run with:
```bash
iex -S mix test --trace
```

### Print Debugging

```elixir
test "with debug output" do
  IO.inspect(some_value, label: "Debug")
  # or
  dbg(some_value)
end
```

## Common Test Patterns

### Testing Validations

```elixir
test "validates required field" do
  assert {:error, %Ash.Error.Invalid{}} = Resource.create(%{})
end
```

### Testing Relationships

```elixir
test "loads relationship" do
  parent = Parent.create!(attrs)
  Child.create!(%{parent_id: parent.id})

  {:ok, loaded} = Parent.by_id(parent.id, load: [:children])
  assert length(loaded.children) == 1
end
```

### Testing Custom Actions

```elixir
test "custom action works" do
  resource = Resource.create!(attrs)
  {:ok, updated} = Resource.custom_action(resource)
  assert updated.some_field == expected_value
end
```

## Best Practices

1. **Use Descriptive Test Names**: `test "validates user email is required"`
2. **One Assertion Per Test**: Focus each test on a single behavior
3. **Setup Helpers**: Extract common setup to `setup` blocks or helper functions
4. **Test Edge Cases**: Empty lists, nil values, boundary conditions
5. **Test Happy and Sad Paths**: Both successful and error scenarios
6. **Isolate Tests**: Each test should be independent
7. **Use Factories**: Consider using factories for complex test data

## Troubleshooting

### Database Connection Issues

```bash
# Check PostgreSQL is running
pg_isready -h localhost -p 5432

# Recreate test database
MIX_ENV=test mix ecto.drop
MIX_ENV=test mix ecto.create
MIX_ENV=test mix ecto.migrate
```

### Stale Data Issues

```bash
# Reset test database
MIX_ENV=test mix ecto.reset
```

### Compilation Issues

```bash
# Clean and recompile
mix clean
mix compile
```

## Performance

### Async Tests

For tests that don't share resources:

```elixir
use AshVoucherPoc.DataCase, async: true
```

**Note**: Only use `async: true` when tests don't depend on shared state.

### Running Tests in Parallel

```bash
# Run with 4 parallel test processes
mix test --max-cases 4
```

## Resources

- [ExUnit Documentation](https://hexdocs.pm/ex_unit)
- [Ash Testing Guide](https://hexdocs.pm/ash/testing.html)
- [Ecto SQL Sandbox](https://hexdocs.pm/ecto_sql/Ecto.Adapters.SQL.Sandbox.html)
