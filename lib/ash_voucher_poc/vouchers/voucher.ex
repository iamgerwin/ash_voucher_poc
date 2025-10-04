defmodule AshVoucherPoc.Vouchers.Voucher do
  use Ash.Resource,
    domain: AshVoucherPoc.Domain,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshJsonApi.Resource]

  json_api do
    type "voucher"

    routes do
      base "/vouchers"
      get :read
      index :read
      post :create
      patch :update
      delete :destroy

      patch :use_voucher, route: "/:id/use"
    end
  end

  postgres do
    table "vouchers"
    repo AshVoucherPoc.Repo

    references do
      reference :comments, on_delete: :delete
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :code, :string do
      allow_nil? false
      public? true
    end

    attribute :discount_amount, :decimal do
      allow_nil? false
      public? true
    end

    attribute :discount_type, :atom do
      constraints one_of: [:percentage, :fixed]
      allow_nil? false
      public? true
    end

    attribute :valid_from, :utc_datetime do
      allow_nil? false
      public? true
    end

    attribute :valid_until, :utc_datetime do
      allow_nil? false
      public? true
    end

    attribute :is_active, :boolean do
      default true
      public? true
    end

    attribute :max_uses, :integer do
      public? true
    end

    attribute :used_count, :integer do
      default 0
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    has_many :comments, AshVoucherPoc.Comments.Comment do
      filter expr(commentable_type == :voucher)
      destination_attribute :commentable_id
    end
  end

  actions do
    defaults [:destroy]

    read :read do
      primary? true

      # Enable pagination
      pagination do
        offset? true      # ?page[offset]=0&page[limit]=10
        keyset? true      # Cursor-based pagination
        countable true    # Include total count
        default_limit 20
        max_page_size 100
      end
    end

    create :create do
      accept [:code, :discount_amount, :discount_type, :valid_from, :valid_until, :is_active, :max_uses]
    end

    update :update do
      accept [:code, :discount_amount, :discount_type, :valid_from, :valid_until, :is_active, :max_uses, :used_count]
    end

    update :use_voucher do
      require_atomic? false
      change fn changeset, _ ->
        used_count = Ash.Changeset.get_attribute(changeset, :used_count) || 0
        Ash.Changeset.change_attribute(changeset, :used_count, used_count + 1)
      end
    end
  end

  validations do
    validate compare(:valid_until, greater_than: :valid_from),
      message: "Valid until must be after valid from"

    validate compare(:discount_amount, greater_than: 0),
      message: "Discount amount must be greater than 0"
  end

  code_interface do
    define :create
    define :read
    define :update
    define :destroy
    define :use_voucher
    define :by_id, action: :read, get_by: [:id]
    define :by_code, action: :read, get_by: [:code]
  end
end
