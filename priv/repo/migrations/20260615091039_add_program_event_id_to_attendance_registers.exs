defmodule NacApp.Repo.Migrations.AddProgramEventIdToAttendanceRegisters do
  use Ecto.Migration

  def up do
    drop_if_exists index(
                     :attendance_registers,
                     [:congrgation_register_id, :practice_date, :register_scope, :choir_level_id],
                     name: :attendance_registers_member_date_scope_choir_level_index
                   )

    alter table(:attendance_registers) do
      add :program_event_id, references(:programevent)
    end

    create index(:attendance_registers, [:program_event_id])

    create unique_index(
             :attendance_registers,
             [
               :congrgation_register_id,
               :practice_date,
               :register_scope,
               :choir_level_id,
               :program_event_id
             ],
             name: :attendance_registers_member_date_scope_level_program_index
           )
  end

  def down do
    drop_if_exists index(
                     :attendance_registers,
                     [
                       :congrgation_register_id,
                       :practice_date,
                       :register_scope,
                       :choir_level_id,
                       :program_event_id
                     ],
                     name: :attendance_registers_member_date_scope_level_program_index
                   )

    drop_if_exists index(:attendance_registers, [:program_event_id])

    alter table(:attendance_registers) do
      remove :program_event_id
    end

    create unique_index(
             :attendance_registers,
             [:congrgation_register_id, :practice_date, :register_scope, :choir_level_id],
             name: :attendance_registers_member_date_scope_choir_level_index
           )
  end
end
