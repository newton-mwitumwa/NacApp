defmodule NacApp.Repo.Migrations.DifferentiateAttendanceByChoirLevel do
  use Ecto.Migration

  def up do
    drop_if_exists index(:attendance_registers, [:congrgation_register_id, :practice_date],
                     name: :attendance_registers_member_practice_date_index
                   )

    create unique_index(
             :attendance_registers,
             [:congrgation_register_id, :practice_date, :register_scope, :choir_level_id],
             name: :attendance_registers_member_date_scope_choir_level_index
           )
  end

  def down do
    drop_if_exists index(
                     :attendance_registers,
                     [:congrgation_register_id, :practice_date, :register_scope, :choir_level_id],
                     name: :attendance_registers_member_date_scope_choir_level_index
                   )

    create unique_index(:attendance_registers, [:congrgation_register_id, :practice_date],
             name: :attendance_registers_member_practice_date_index
           )
  end
end
