defmodule NacApp.Repo.Migrations.CreateAnnouncements do
  use Ecto.Migration

  def change do
    create table(:announcements) do
      add :announcement, :string
      add :announcement_type, :string
      add :duration, :string
      add :date_and_time, :naive_datetime
      add :venue, :string
      add :description, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
