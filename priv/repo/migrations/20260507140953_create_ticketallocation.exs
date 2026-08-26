defmodule NacApp.Repo.Migrations.CreateTicketallocation do
  use Ecto.Migration

  def change do
    create table(:ticketallocation) do
      add :class_id, :integer
      add :receipt_number, :string
      add :first_name, :string
      add :last_name, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
