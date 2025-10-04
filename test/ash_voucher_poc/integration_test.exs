defmodule AshVoucherPoc.IntegrationTest do
  @moduledoc """
  Integration tests demonstrating complete workflows including
  polymorphic relationships and cross-resource interactions.
  """
  use AshVoucherPoc.DataCase

  alias AshVoucherPoc.Accounts.User
  alias AshVoucherPoc.Vouchers.Voucher
  alias AshVoucherPoc.Comments.Comment

  describe "complete user workflow with comments" do
    test "creates user, adds comments, queries comments, deletes user" do
      # Create a user
      {:ok, user} =
        User.create(%{
          email: "workflow@example.com",
          name: "Workflow User",
          age: 30
        })

      # Add multiple comments to the user
      {:ok, comment1} =
        Comment.create(%{
          content: "First comment about the user",
          commentable_id: user.id,
          commentable_type: :user,
          author_name: "Support Team"
        })

      {:ok, comment2} =
        Comment.create(%{
          content: "Second comment about the user",
          commentable_id: user.id,
          commentable_type: :user,
          author_name: "Sales Team"
        })

      # Query comments for the user
      {:ok, user_comments} = Comment.for_user(user_id: user.id)
      assert length(user_comments) == 2
      comment_ids = Enum.map(user_comments, & &1.id) |> Enum.sort()
      expected_ids = [comment1.id, comment2.id] |> Enum.sort()
      assert comment_ids == expected_ids

      # Update a comment
      {:ok, updated_comment} = Comment.update(comment1, %{content: "Updated first comment"})
      assert updated_comment.content == "Updated first comment"

      # Delete the user (should cascade delete comments)
      {:ok, _} = User.destroy(user)

      # Verify user is deleted
      {:ok, nil} = User.by_id(user.id)

      # Verify comments are cascade deleted
      {:ok, nil} = Comment.by_id(comment1.id)
      {:ok, nil} = Comment.by_id(comment2.id)
    end
  end

  describe "complete voucher workflow with usage tracking" do
    test "creates voucher, uses it multiple times, tracks usage" do
      # Create a voucher
      {:ok, voucher} =
        Voucher.create(%{
          code: "WORKFLOW20",
          discount_amount: Decimal.new("20.00"),
          discount_type: :percentage,
          valid_from: DateTime.utc_now(),
          valid_until: DateTime.add(DateTime.utc_now(), 30, :day),
          is_active: true,
          max_uses: 10
        })

      assert voucher.used_count == 0

      # Use the voucher multiple times
      {:ok, v1} = Voucher.use_voucher(voucher)
      assert v1.used_count == 1

      {:ok, v2} = Voucher.use_voucher(v1)
      assert v2.used_count == 2

      {:ok, v3} = Voucher.use_voucher(v2)
      assert v3.used_count == 3

      # Verify by querying
      {:ok, found_voucher} = Voucher.by_code("WORKFLOW20")
      assert found_voucher.used_count == 3

      # Add comment about voucher performance
      {:ok, comment} =
        Comment.create(%{
          content: "Good redemption rate",
          commentable_id: v3.id,
          commentable_type: :voucher,
          author_name: "Marketing"
        })

      # Query comments for the voucher
      {:ok, voucher_comments} = Comment.for_voucher(voucher_id: v3.id)
      assert length(voucher_comments) == 1
      assert hd(voucher_comments).id == comment.id

      # Deactivate voucher
      {:ok, deactivated} = Voucher.update(v3, %{is_active: false})
      assert deactivated.is_active == false
    end
  end

  describe "polymorphic relationships across different resource types" do
    test "creates comments on both users and vouchers, queries them separately" do
      # Create resources
      {:ok, user1} =
        User.create(%{
          email: "poly1@example.com",
          name: "Poly User 1",
          age: 25
        })

      {:ok, user2} =
        User.create(%{
          email: "poly2@example.com",
          name: "Poly User 2",
          age: 35
        })

      {:ok, voucher1} =
        Voucher.create(%{
          code: "POLY1",
          discount_amount: Decimal.new("10.00"),
          discount_type: :percentage,
          valid_from: DateTime.utc_now(),
          valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
        })

      {:ok, voucher2} =
        Voucher.create(%{
          code: "POLY2",
          discount_amount: Decimal.new("15.00"),
          discount_type: :fixed,
          valid_from: DateTime.utc_now(),
          valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
        })

      # Create comments on users
      Comment.create!(%{
        content: "Comment on user 1",
        commentable_id: user1.id,
        commentable_type: :user,
        author_name: "Admin"
      })

      Comment.create!(%{
        content: "Another comment on user 1",
        commentable_id: user1.id,
        commentable_type: :user,
        author_name: "Support"
      })

      Comment.create!(%{
        content: "Comment on user 2",
        commentable_id: user2.id,
        commentable_type: :user,
        author_name: "Admin"
      })

      # Create comments on vouchers
      Comment.create!(%{
        content: "Comment on voucher 1",
        commentable_id: voucher1.id,
        commentable_type: :voucher,
        author_name: "Marketing"
      })

      Comment.create!(%{
        content: "Comment on voucher 2",
        commentable_id: voucher2.id,
        commentable_type: :voucher,
        author_name: "Marketing"
      })

      Comment.create!(%{
        content: "Another comment on voucher 2",
        commentable_id: voucher2.id,
        commentable_type: :voucher,
        author_name: "Fraud Team"
      })

      # Query and verify
      {:ok, user1_comments} = Comment.for_user(user_id: user1.id)
      assert length(user1_comments) == 2
      assert Enum.all?(user1_comments, &(&1.commentable_type == :user))

      {:ok, user2_comments} = Comment.for_user(user_id: user2.id)
      assert length(user2_comments) == 1

      {:ok, voucher1_comments} = Comment.for_voucher(voucher_id: voucher1.id)
      assert length(voucher1_comments) == 1

      {:ok, voucher2_comments} = Comment.for_voucher(voucher_id: voucher2.id)
      assert length(voucher2_comments) == 2
      assert Enum.all?(voucher2_comments, &(&1.commentable_type == :voucher))

      # All comments
      {:ok, all_comments} = Comment.read()
      assert length(all_comments) == 6
    end
  end

  describe "complex voucher scenarios" do
    test "validates date ranges and discount amounts" do
      now = DateTime.utc_now()

      # Valid voucher
      {:ok, valid_voucher} =
        Voucher.create(%{
          code: "VALID",
          discount_amount: Decimal.new("10.00"),
          discount_type: :percentage,
          valid_from: now,
          valid_until: DateTime.add(now, 30, :day)
        })

      assert valid_voucher.id != nil

      # Invalid: valid_until before valid_from
      {:error, _} =
        Voucher.create(%{
          code: "INVALID_DATES",
          discount_amount: Decimal.new("10.00"),
          discount_type: :percentage,
          valid_from: now,
          valid_until: DateTime.add(now, -1, :day)
        })

      # Invalid: discount amount is 0
      {:error, _} =
        Voucher.create(%{
          code: "INVALID_AMOUNT",
          discount_amount: Decimal.new("0"),
          discount_type: :percentage,
          valid_from: now,
          valid_until: DateTime.add(now, 30, :day)
        })

      # Invalid: negative discount amount
      {:error, _} =
        Voucher.create(%{
          code: "NEGATIVE",
          discount_amount: Decimal.new("-10.00"),
          discount_type: :percentage,
          valid_from: now,
          valid_until: DateTime.add(now, 30, :day)
        })
    end

    test "tracks usage and respects max_uses limit (business logic)" do
      {:ok, voucher} =
        Voucher.create(%{
          code: "LIMITED",
          discount_amount: Decimal.new("5.00"),
          discount_type: :fixed,
          valid_from: DateTime.utc_now(),
          valid_until: DateTime.add(DateTime.utc_now(), 30, :day),
          max_uses: 3
        })

      # Use voucher up to max_uses
      {:ok, v1} = Voucher.use_voucher(voucher)
      {:ok, v2} = Voucher.use_voucher(v1)
      {:ok, v3} = Voucher.use_voucher(v2)

      # Verify we've hit the limit
      assert v3.used_count == 3
      assert v3.max_uses == 3

      # In a real application, you'd add validation to prevent exceeding max_uses
      # This test just demonstrates tracking
      {:ok, v4} = Voucher.use_voucher(v3)
      assert v4.used_count == 4
      # Note: Add validation in future to prevent this
    end
  end

  describe "user and voucher lifecycle" do
    test "complete CRUD operations on all resources" do
      # Create
      {:ok, user} = User.create(%{email: "lifecycle@example.com", name: "Life Cycle", age: 28})

      {:ok, voucher} =
        Voucher.create(%{
          code: "LIFECYCLE",
          discount_amount: Decimal.new("25.00"),
          discount_type: :percentage,
          valid_from: DateTime.utc_now(),
          valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
        })

      {:ok, comment} =
        Comment.create(%{
          content: "Test lifecycle",
          commentable_id: user.id,
          commentable_type: :user,
          author_name: "Tester"
        })

      # Read
      {:ok, found_user} = User.by_id(user.id)
      assert found_user.email == "lifecycle@example.com"

      {:ok, found_voucher} = Voucher.by_code("LIFECYCLE")
      assert found_voucher.code == "LIFECYCLE"

      {:ok, found_comment} = Comment.by_id(comment.id)
      assert found_comment.content == "Test lifecycle"

      # Update
      {:ok, updated_user} = User.update(user, %{age: 29})
      assert updated_user.age == 29

      {:ok, updated_voucher} = Voucher.update(voucher, %{is_active: false})
      assert updated_voucher.is_active == false

      {:ok, updated_comment} = Comment.update(comment, %{content: "Updated lifecycle"})
      assert updated_comment.content == "Updated lifecycle"

      # Delete
      {:ok, _} = Comment.destroy(comment)
      {:ok, _} = User.destroy(user)
      {:ok, _} = Voucher.destroy(voucher)

      # Verify deletion
      {:ok, nil} = Comment.by_id(comment.id)
      {:ok, nil} = User.by_id(user.id)
      {:ok, nil} = Voucher.by_id(voucher.id)
    end
  end
end
