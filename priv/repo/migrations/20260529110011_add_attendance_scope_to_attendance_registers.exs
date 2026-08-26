defmodule NacApp.Repo.Migrations.AddAttendanceScopeToAttendanceRegisters do
  use Ecto.Migration

  def change do
    alter table(:attendance_registers) do
      add :register_scope, :string, default: "member", null: false
      add :choir_level_id, :integer
    end

    create index(:attendance_registers, [:register_scope])
    create index(:attendance_registers, [:choir_level_id])
  end
end
