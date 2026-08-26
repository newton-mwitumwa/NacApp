defmodule NacApp.Repo.Migrations.AddGroupFieldsToAttendanceRegisters do
  use Ecto.Migration

  def change do
    alter table(:attendance_registers) do
      add :congregation_id, :integer
      add :region_id, :integer
      add :area_id, :integer
      add :district_id, :integer
    end

    create index(:attendance_registers, [:congregation_id])
    create index(:attendance_registers, [:region_id])
    create index(:attendance_registers, [:area_id])
    create index(:attendance_registers, [:district_id])
  end
end
