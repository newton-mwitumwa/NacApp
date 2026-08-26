defmodule NacApp.Repo.Migrations.CreateTicketclasses do
  use Ecto.Migration

  def change do
    create table(:ticketclasses) do
      add :class_name, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
