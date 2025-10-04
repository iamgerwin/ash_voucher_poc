defmodule AshVoucherPoc.Accounts.User do
  use Ash.Resource,
    domain: AshVoucherPoc.Domain,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshJsonApi.Resource]

  json_api do
    type "user"

    routes do
      base "/users"
      get :read
      index :read
      post :create
      patch :update
      delete :destroy
    end
  end

  postgres do
    table "users"
    repo AshVoucherPoc.Repo

    references do
      reference :comments, on_delete: :delete
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :email, :string do
      allow_nil? false
      public? true
    end

    attribute :name, :string do
      allow_nil? false
      public? true
    end

    attribute :age, :integer do
      public? true
    end

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    has_many :comments, AshVoucherPoc.Comments.Comment do
      filter expr(commentable_type == :user)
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
      accept [:email, :name, :age]
    end

    update :update do
      accept [:email, :name, :age]
    end
  end

  code_interface do
    define :create
    define :read
    define :update
    define :destroy
    define :by_id, action: :read, get_by: [:id]
  end
end
