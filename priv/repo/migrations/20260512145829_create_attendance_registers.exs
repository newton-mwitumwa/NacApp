defmodule NacApp.Repo.Migrations.CreateAttendanceRegisters do
  use Ecto.Migration

  def change do
    create table(:attendance_registers) do
      add :congrgation_register_id, :integer, null: false
      add :practice_date, :date, null: false
      add :attendance_status, :string, null: false
      add :missed_reason, :string
      add :notes, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string, null: false, default: "A"

      timestamps(type: :utc_datetime)
    end

    create index(:attendance_registers, [:congrgation_register_id])
    create index(:attendance_registers, [:practice_date])

    create unique_index(:attendance_registers, [:congrgation_register_id, :practice_date],
             name: :attendance_registers_member_practice_date_index
           )
  end
end
