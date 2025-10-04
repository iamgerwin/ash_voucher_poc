defmodule AshVoucherPoc.Comments.CommentTest do
  use AshVoucherPoc.DataCase

  alias AshVoucherPoc.Accounts.User
  alias AshVoucherPoc.Vouchers.Voucher
  alias AshVoucherPoc.Comments.Comment

  setup do
    user =
      User.create!(%{
        email: "test@example.com",
        name: "Test User",
        age: 25
      })

    voucher =
      Voucher.create!(%{
        code: "TESTCODE",
        discount_amount: Decimal.new("10.00"),
        discount_type: :percentage,
        valid_from: DateTime.utc_now(),
        valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
      })

    %{user: user, voucher: voucher}
  end

  describe "create/1 - polymorphic relationship" do
    test "creates a comment on a user", %{user: user} do
      attrs = %{
        content: "Great customer!",
        commentable_id: user.id,
        commentable_type: :user,
        author_name: "Support"
      }

      assert {:ok, comment} = Comment.create(attrs)
      assert comment.content == "Great customer!"
      assert comment.commentable_id == user.id
      assert comment.commentable_type == :user
      assert comment.author_name == "Support"
    end

    test "creates a comment on a voucher", %{voucher: voucher} do
      attrs = %{
        content: "Popular voucher",
        commentable_id: voucher.id,
        commentable_type: :voucher,
        author_name: "Marketing"
      }

      assert {:ok, comment} = Comment.create(attrs)
      assert comment.content == "Popular voucher"
      assert comment.commentable_id == voucher.id
      assert comment.commentable_type == :voucher
      assert comment.author_name == "Marketing"
    end

    test "requires content" do
      attrs = %{
        commentable_id: Ash.UUID.generate(),
        commentable_type: :user,
        author_name: "Test"
      }

      assert {:error, %Ash.Error.Invalid{}} = Comment.create(attrs)
    end

    test "requires commentable_id" do
      attrs = %{
        content: "Test comment",
        commentable_type: :user,
        author_name: "Test"
      }

      assert {:error, %Ash.Error.Invalid{}} = Comment.create(attrs)
    end

    test "requires commentable_type" do
      attrs = %{
        content: "Test comment",
        commentable_id: Ash.UUID.generate(),
        author_name: "Test"
      }

      assert {:error, %Ash.Error.Invalid{}} = Comment.create(attrs)
    end

    test "requires author_name" do
      attrs = %{
        content: "Test comment",
        commentable_id: Ash.UUID.generate(),
        commentable_type: :user
      }

      assert {:error, %Ash.Error.Invalid{}} = Comment.create(attrs)
    end

    test "validates user exists when commentable_type is :user" do
      non_existent_user_id = Ash.UUID.generate()

      attrs = %{
        content: "Test comment",
        commentable_id: non_existent_user_id,
        commentable_type: :user,
        author_name: "Test"
      }

      assert {:error, error} = Comment.create(attrs)
      assert error.__struct__ == Ash.Error.Invalid
    end

    test "validates voucher exists when commentable_type is :voucher" do
      non_existent_voucher_id = Ash.UUID.generate()

      attrs = %{
        content: "Test comment",
        commentable_id: non_existent_voucher_id,
        commentable_type: :voucher,
        author_name: "Test"
      }

      assert {:error, error} = Comment.create(attrs)
      assert error.__struct__ == Ash.Error.Invalid
    end
  end

  describe "read/0" do
    test "returns all comments", %{user: user, voucher: voucher} do
      Comment.create!(%{
        content: "Comment 1",
        commentable_id: user.id,
        commentable_type: :user,
        author_name: "Author 1"
      })

      Comment.create!(%{
        content: "Comment 2",
        commentable_id: voucher.id,
        commentable_type: :voucher,
        author_name: "Author 2"
      })

      assert {:ok, comments} = Comment.read()
      assert length(comments) == 2
    end

    test "returns empty list when no comments" do
      assert {:ok, []} = Comment.read()
    end
  end

  describe "for_user/1 - polymorphic query" do
    test "returns only comments for a specific user", %{user: user, voucher: voucher} do
      user_comment =
        Comment.create!(%{
          content: "User comment",
          commentable_id: user.id,
          commentable_type: :user,
          author_name: "Author"
        })

      Comment.create!(%{
        content: "Voucher comment",
        commentable_id: voucher.id,
        commentable_type: :voucher,
        author_name: "Author"
      })

      assert {:ok, comments} = Comment.for_user(user_id: user.id)
      assert length(comments) == 1
      assert hd(comments).id == user_comment.id
      assert hd(comments).commentable_type == :user
    end

    test "returns multiple comments for the same user", %{user: user} do
      Comment.create!(%{
        content: "Comment 1",
        commentable_id: user.id,
        commentable_type: :user,
        author_name: "Author 1"
      })

      Comment.create!(%{
        content: "Comment 2",
        commentable_id: user.id,
        commentable_type: :user,
        author_name: "Author 2"
      })

      assert {:ok, comments} = Comment.for_user(user_id: user.id)
      assert length(comments) == 2
      assert Enum.all?(comments, &(&1.commentable_type == :user))
      assert Enum.all?(comments, &(&1.commentable_id == user.id))
    end

    test "returns empty list when user has no comments", %{user: user} do
      assert {:ok, []} = Comment.for_user(user_id: user.id)
    end
  end

  describe "for_voucher/1 - polymorphic query" do
    test "returns only comments for a specific voucher", %{user: user, voucher: voucher} do
      Comment.create!(%{
        content: "User comment",
        commentable_id: user.id,
        commentable_type: :user,
        author_name: "Author"
      })

      voucher_comment =
        Comment.create!(%{
          content: "Voucher comment",
          commentable_id: voucher.id,
          commentable_type: :voucher,
          author_name: "Author"
        })

      assert {:ok, comments} = Comment.for_voucher(voucher_id: voucher.id)
      assert length(comments) == 1
      assert hd(comments).id == voucher_comment.id
      assert hd(comments).commentable_type == :voucher
    end

    test "returns multiple comments for the same voucher", %{voucher: voucher} do
      Comment.create!(%{
        content: "Comment 1",
        commentable_id: voucher.id,
        commentable_type: :voucher,
        author_name: "Author 1"
      })

      Comment.create!(%{
        content: "Comment 2",
        commentable_id: voucher.id,
        commentable_type: :voucher,
        author_name: "Author 2"
      })

      assert {:ok, comments} = Comment.for_voucher(voucher_id: voucher.id)
      assert length(comments) == 2
      assert Enum.all?(comments, &(&1.commentable_type == :voucher))
      assert Enum.all?(comments, &(&1.commentable_id == voucher.id))
    end

    test "returns empty list when voucher has no comments", %{voucher: voucher} do
      assert {:ok, []} = Comment.for_voucher(voucher_id: voucher.id)
    end
  end

  describe "update/2" do
    test "updates comment content and author_name", %{user: user} do
      comment =
        Comment.create!(%{
          content: "Original content",
          commentable_id: user.id,
          commentable_type: :user,
          author_name: "Original Author"
        })

      assert {:ok, updated} =
               Comment.update(comment, %{
                 content: "Updated content",
                 author_name: "Updated Author"
               })

      assert updated.content == "Updated content"
      assert updated.author_name == "Updated Author"
    end

    test "cannot change commentable_id or commentable_type via update", %{user: user} do
      comment =
        Comment.create!(%{
          content: "Test",
          commentable_id: user.id,
          commentable_type: :user,
          author_name: "Author"
        })

      # These fields are not in the accept list for update action
      {:ok, updated} = Comment.update(comment, %{commentable_type: :voucher})

      # Should not have changed
      assert updated.commentable_type == :user
    end
  end

  describe "destroy/1" do
    test "deletes a comment", %{user: user} do
      comment =
        Comment.create!(%{
          content: "To be deleted",
          commentable_id: user.id,
          commentable_type: :user,
          author_name: "Author"
        })

      assert {:ok, _} = Comment.destroy(comment)
      assert {:ok, nil} = Comment.by_id(comment.id)
    end
  end

  describe "cascade delete" do
    test "deleting a user deletes its comments", %{user: user} do
      comment =
        Comment.create!(%{
          content: "User comment",
          commentable_id: user.id,
          commentable_type: :user,
          author_name: "Author"
        })

      User.destroy!(user)

      assert {:ok, nil} = Comment.by_id(comment.id)
    end

    test "deleting a voucher deletes its comments", %{voucher: voucher} do
      comment =
        Comment.create!(%{
          content: "Voucher comment",
          commentable_id: voucher.id,
          commentable_type: :voucher,
          author_name: "Author"
        })

      Voucher.destroy!(voucher)

      assert {:ok, nil} = Comment.by_id(comment.id)
    end
  end

  describe "timestamps" do
    test "sets inserted_at and updated_at on creation", %{user: user} do
      comment =
        Comment.create!(%{
          content: "Test",
          commentable_id: user.id,
          commentable_type: :user,
          author_name: "Author"
        })

      assert comment.inserted_at != nil
      assert comment.updated_at != nil
    end
  end
end
