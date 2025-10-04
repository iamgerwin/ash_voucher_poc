defmodule AshVoucherPoc.Vouchers.VoucherTest do
  use AshVoucherPoc.DataCase

  alias AshVoucherPoc.Vouchers.Voucher

  describe "create/1" do
    test "creates a voucher with valid attributes" do
      attrs = %{
        code: "SAVE20",
        discount_amount: Decimal.new("20.00"),
        discount_type: :percentage,
        valid_from: DateTime.utc_now(),
        valid_until: DateTime.add(DateTime.utc_now(), 30, :day),
        is_active: true,
        max_uses: 100
      }

      assert {:ok, voucher} = Voucher.create(attrs)
      assert voucher.code == "SAVE20"
      assert Decimal.equal?(voucher.discount_amount, Decimal.new("20.00"))
      assert voucher.discount_type == :percentage
      assert voucher.is_active == true
      assert voucher.max_uses == 100
      assert voucher.used_count == 0
    end

    test "requires code" do
      attrs = %{
        discount_amount: Decimal.new("20.00"),
        discount_type: :percentage,
        valid_from: DateTime.utc_now(),
        valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
      }

      assert {:error, %Ash.Error.Invalid{}} = Voucher.create(attrs)
    end

    test "requires discount_amount" do
      attrs = %{
        code: "SAVE20",
        discount_type: :percentage,
        valid_from: DateTime.utc_now(),
        valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
      }

      assert {:error, %Ash.Error.Invalid{}} = Voucher.create(attrs)
    end

    test "validates discount_amount is greater than 0" do
      attrs = %{
        code: "SAVE20",
        discount_amount: Decimal.new("0"),
        discount_type: :percentage,
        valid_from: DateTime.utc_now(),
        valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
      }

      assert {:error, %Ash.Error.Invalid{}} = Voucher.create(attrs)
    end

    test "validates valid_until is after valid_from" do
      now = DateTime.utc_now()

      attrs = %{
        code: "SAVE20",
        discount_amount: Decimal.new("20.00"),
        discount_type: :percentage,
        valid_from: now,
        valid_until: DateTime.add(now, -1, :day)
      }

      assert {:error, %Ash.Error.Invalid{}} = Voucher.create(attrs)
    end

    test "accepts percentage discount type" do
      attrs = %{
        code: "SAVE20",
        discount_amount: Decimal.new("20.00"),
        discount_type: :percentage,
        valid_from: DateTime.utc_now(),
        valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
      }

      assert {:ok, voucher} = Voucher.create(attrs)
      assert voucher.discount_type == :percentage
    end

    test "accepts fixed discount type" do
      attrs = %{
        code: "SAVE50",
        discount_amount: Decimal.new("50.00"),
        discount_type: :fixed,
        valid_from: DateTime.utc_now(),
        valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
      }

      assert {:ok, voucher} = Voucher.create(attrs)
      assert voucher.discount_type == :fixed
    end

    test "defaults is_active to true" do
      attrs = %{
        code: "SAVE20",
        discount_amount: Decimal.new("20.00"),
        discount_type: :percentage,
        valid_from: DateTime.utc_now(),
        valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
      }

      assert {:ok, voucher} = Voucher.create(attrs)
      assert voucher.is_active == true
    end

    test "defaults used_count to 0" do
      attrs = %{
        code: "SAVE20",
        discount_amount: Decimal.new("20.00"),
        discount_type: :percentage,
        valid_from: DateTime.utc_now(),
        valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
      }

      assert {:ok, voucher} = Voucher.create(attrs)
      assert voucher.used_count == 0
    end
  end

  describe "read/0" do
    test "returns all vouchers" do
      create_voucher("CODE1")
      create_voucher("CODE2")

      assert {:ok, vouchers} = Voucher.read()
      assert length(vouchers) == 2
    end

    test "returns empty list when no vouchers" do
      assert {:ok, []} = Voucher.read()
    end
  end

  describe "by_id/1" do
    test "returns voucher by id" do
      voucher = create_voucher("TESTCODE")

      assert {:ok, found_voucher} = Voucher.by_id(voucher.id)
      assert found_voucher.id == voucher.id
      assert found_voucher.code == "TESTCODE"
    end

    test "returns nil for non-existent id" do
      assert {:ok, nil} = Voucher.by_id(Ash.UUID.generate())
    end
  end

  describe "by_code/1" do
    test "returns voucher by code" do
      voucher = create_voucher("FINDME")

      assert {:ok, found_voucher} = Voucher.by_code("FINDME")
      assert found_voucher.id == voucher.id
      assert found_voucher.code == "FINDME"
    end

    test "returns nil for non-existent code" do
      assert {:ok, nil} = Voucher.by_code("NOTFOUND")
    end
  end

  describe "update/2" do
    test "updates voucher attributes" do
      voucher = create_voucher("OLDCODE")

      assert {:ok, updated} = Voucher.update(voucher, %{code: "NEWCODE", is_active: false})
      assert updated.code == "NEWCODE"
      assert updated.is_active == false
    end

    test "can update used_count" do
      voucher = create_voucher("CODE")

      assert {:ok, updated} = Voucher.update(voucher, %{used_count: 5})
      assert updated.used_count == 5
    end
  end

  describe "use_voucher/1" do
    test "increments used_count by 1" do
      voucher = create_voucher("USE_ME")
      assert voucher.used_count == 0

      assert {:ok, updated} = Voucher.use_voucher(voucher)
      assert updated.used_count == 1
    end

    test "increments used_count multiple times" do
      voucher = create_voucher("USE_ME")

      {:ok, v1} = Voucher.use_voucher(voucher)
      assert v1.used_count == 1

      {:ok, v2} = Voucher.use_voucher(v1)
      assert v2.used_count == 2

      {:ok, v3} = Voucher.use_voucher(v2)
      assert v3.used_count == 3
    end
  end

  describe "destroy/1" do
    test "deletes a voucher" do
      voucher = create_voucher("DELETE_ME")

      assert {:ok, _} = Voucher.destroy(voucher)
      assert {:ok, nil} = Voucher.by_id(voucher.id)
    end
  end

  describe "timestamps" do
    test "sets inserted_at and updated_at on creation" do
      voucher = create_voucher("TIMESTAMP_TEST")

      assert voucher.inserted_at != nil
      assert voucher.updated_at != nil
    end
  end

  # Helper function to create a voucher with minimal required fields
  defp create_voucher(code) do
    Voucher.create!(%{
      code: code,
      discount_amount: Decimal.new("10.00"),
      discount_type: :percentage,
      valid_from: DateTime.utc_now(),
      valid_until: DateTime.add(DateTime.utc_now(), 30, :day)
    })
  end
end
