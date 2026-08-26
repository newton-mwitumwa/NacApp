defmodule NacApp.Repo.Migrations.CreateSiteSettings do
  use Ecto.Migration

  def change do
    create table(:site_settings) do
      add :key, :string, null: false
      add :value, :string, null: false, default: "false"
      add :created_by, :integer
      add :updated_by, :integer

      timestamps(type: :utc_datetime)
    end

    create unique_index(:site_settings, [:key])
  end
end
