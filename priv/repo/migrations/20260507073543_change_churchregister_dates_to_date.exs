defmodule NacApp.Repo.Migrations.ChangeChurchregisterDatesToDate do
  use Ecto.Migration

  def up do
    alter table(:churchregisters) do
      modify :date_of_baptism, :date, from: :naive_datetime
      modify :holy_sealing_date, :date, from: :naive_datetime
      modify :date_of_birth, :date, from: :naive_datetime
    end
  end

  def down do
    alter table(:churchregisters) do
      modify :date_of_baptism, :naive_datetime, from: :date
      modify :holy_sealing_date, :naive_datetime, from: :date
      modify :date_of_birth, :naive_datetime, from: :date
    end
  end
end
