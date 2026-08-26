defmodule NacApp.Repo.Migrations.CreateLogs do
  use Ecto.Migration

  def change do
    create table(:logs) do
      add :activity, :string
      add :description, :string
      add :ip_address, :string
      add :user_id, :string
      add :os_type, :string

      timestamps(type: :utc_datetime)
    end
  end
end
