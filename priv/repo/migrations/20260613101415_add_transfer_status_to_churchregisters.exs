defmodule NacApp.Repo.Migrations.AddTransferStatusToChurchregisters do
  use Ecto.Migration

  def change do
    alter table(:churchregisters) do
      add :transfer_status, :string, default: "available", null: false
    end
  end
end
