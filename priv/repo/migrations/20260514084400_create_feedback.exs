defmodule NacApp.Repo.Migrations.CreateFeedback do
  use Ecto.Migration

  def change do
    create table(:feedback) do
      add :reporter_name, :string
      add :reporter_email, :string
      add :protection_value, :string
      add :message, :string
      add :isagree, :boolean, default: false, null: false
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
