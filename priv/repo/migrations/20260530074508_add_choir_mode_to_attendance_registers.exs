defmodule NacApp.Repo.Migrations.AddChoirModeToAttendanceRegisters do
  use Ecto.Migration

  def change do
    alter table(:attendance_registers) do
      add :choir_mode, :string, default: "member", null: false
    end

    create index(:attendance_registers, [:choir_mode])
  end
end
