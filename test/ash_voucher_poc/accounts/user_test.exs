defmodule AshVoucherPoc.Accounts.UserTest do
  use AshVoucherPoc.DataCase

  alias AshVoucherPoc.Accounts.User

  describe "create/1" do
    test "creates a user with valid attributes" do
      attrs = %{
        email: "test@example.com",
        name: "Test User",
        age: 25
      }

      assert {:ok, user} = User.create(attrs)
      assert user.email == "test@example.com"
      assert user.name == "Test User"
      assert user.age == 25
      assert user.id != nil
    end

    test "requires email" do
      attrs = %{
        name: "Test User",
        age: 25
      }

      assert {:error, %Ash.Error.Invalid{}} = User.create(attrs)
    end

    test "requires name" do
      attrs = %{
        email: "test@example.com",
        age: 25
      }

      assert {:error, %Ash.Error.Invalid{}} = User.create(attrs)
    end

    test "age is optional" do
      attrs = %{
        email: "test@example.com",
        name: "Test User"
      }

      assert {:ok, user} = User.create(attrs)
      assert user.age == nil
    end
  end

  describe "read/0" do
    test "returns all users" do
      User.create!(%{email: "user1@example.com", name: "User 1", age: 20})
      User.create!(%{email: "user2@example.com", name: "User 2", age: 30})

      assert {:ok, users} = User.read()
      assert length(users) == 2
    end

    test "returns empty list when no users" do
      assert {:ok, []} = User.read()
    end
  end

  describe "by_id/1" do
    test "returns user by id" do
      {:ok, user} = User.create!(%{email: "test@example.com", name: "Test", age: 25})

      assert {:ok, found_user} = User.by_id(user.id)
      assert found_user.id == user.id
      assert found_user.email == user.email
    end

    test "returns nil for non-existent id" do
      assert {:ok, nil} = User.by_id(Ash.UUID.generate())
    end
  end

  describe "update/2" do
    test "updates user with valid attributes" do
      user = User.create!(%{email: "test@example.com", name: "Test", age: 25})

      assert {:ok, updated_user} = User.update(user, %{age: 30, name: "Updated Name"})
      assert updated_user.age == 30
      assert updated_user.name == "Updated Name"
      assert updated_user.email == user.email
    end

    test "can update email" do
      user = User.create!(%{email: "test@example.com", name: "Test", age: 25})

      assert {:ok, updated_user} = User.update(user, %{email: "new@example.com"})
      assert updated_user.email == "new@example.com"
    end
  end

  describe "destroy/1" do
    test "deletes a user" do
      user = User.create!(%{email: "test@example.com", name: "Test", age: 25})

      assert {:ok, _} = User.destroy(user)
      assert {:ok, nil} = User.by_id(user.id)
    end
  end

  describe "timestamps" do
    test "sets inserted_at and updated_at on creation" do
      {:ok, user} = User.create(%{email: "test@example.com", name: "Test", age: 25})

      assert user.inserted_at != nil
      assert user.updated_at != nil
    end
  end
end
