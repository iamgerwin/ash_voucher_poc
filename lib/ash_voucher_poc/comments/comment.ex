defmodule AshVoucherPoc.Comments.Comment do
  use Ash.Resource,
    domain: AshVoucherPoc.Domain,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshJsonApi.Resource]

  json_api do
    type "comment"

    routes do
      base "/comments"
      get :read
      index :read
      post :create
      patch :update
      delete :destroy
    end
  end

  postgres do
    table "comments"
    repo AshVoucherPoc.Repo
  end

  attributes do
    uuid_primary_key :id

    attribute :content, :string do
      allow_nil? false
      public? true
    end

    # Polymorphic relationship fields
    attribute :commentable_id, :uuid do
      allow_nil? false
      public? true
    end

    attribute :commentable_type, :atom do
      allow_nil? false
      public? true
      constraints one_of: [:user, :voucher]
    end

    attribute :author_name, :string do
      allow_nil? false
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    belongs_to :user, AshVoucherPoc.Accounts.User do
      define_attribute? false
      source_attribute :commentable_id
      attribute_writable? true
    end

    belongs_to :voucher, AshVoucherPoc.Vouchers.Voucher do
      define_attribute? false
      source_attribute :commentable_id
      attribute_writable? true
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
      accept [:content, :commentable_id, :commentable_type, :author_name]
    end

    update :update do
      accept [:content, :author_name]
      require_atomic? false
    end

    read :for_user do
      filter expr(commentable_type == :user)
      argument :user_id, :uuid do
        allow_nil? false
      end

      filter expr(commentable_id == ^arg(:user_id))

      # Enable pagination
      pagination do
        offset? true
        keyset? true
        countable true
        default_limit 20
        max_page_size 100
      end
    end

    read :for_voucher do
      filter expr(commentable_type == :voucher)
      argument :voucher_id, :uuid do
        allow_nil? false
      end

      filter expr(commentable_id == ^arg(:voucher_id))

      # Enable pagination
      pagination do
        offset? true
        keyset? true
        countable true
        default_limit 20
        max_page_size 100
      end
    end
  end

  validations do
    validate fn changeset, _context ->
      commentable_type = Ash.Changeset.get_attribute(changeset, :commentable_type)
      commentable_id = Ash.Changeset.get_attribute(changeset, :commentable_id)

      if commentable_type && commentable_id do
        case commentable_type do
          :user ->
            case AshVoucherPoc.Accounts.User.by_id(commentable_id) do
              {:ok, nil} -> {:error, field: :commentable_id, message: "User not found"}
              {:ok, _} -> :ok
              _ -> :ok
            end

          :voucher ->
            case AshVoucherPoc.Vouchers.Voucher.by_id(commentable_id) do
              {:ok, nil} -> {:error, field: :commentable_id, message: "Voucher not found"}
              {:ok, _} -> :ok
              _ -> :ok
            end

          _ ->
            {:error, field: :commentable_type, message: "Invalid commentable type"}
        end
      else
        :ok
      end
    end
  end

  code_interface do
    define :create
    define :read
    define :update
    define :destroy
    define :by_id, action: :read, get_by: [:id]
    define :for_user
    define :for_voucher
  end
end
