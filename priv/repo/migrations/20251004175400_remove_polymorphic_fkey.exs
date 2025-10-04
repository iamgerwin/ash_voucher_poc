defmodule AshVoucherPoc.Repo.Migrations.RemovePolymorphicFkey do
  use Ecto.Migration

  def change do
    drop constraint(:comments, "comments_commentable_id_fkey")
  end
end
