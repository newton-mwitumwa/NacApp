defmodule NacApp.Repo.Migrations.AddTransferStatusToCongrgationregisters do
  use Ecto.Migration

  def change do
    alter table(:congrgationregisters) do
      add :transfer_status, :string, default: "available", null: false
    end
  end
end
