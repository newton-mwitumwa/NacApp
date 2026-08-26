defmodule NacApp.Repo.Migrations.BackfillAttendanceChoirModeForSqlServer do
  use Ecto.Migration

  def up do
    execute("""
    UPDATE attendance
    SET attendance.choir_mode =
      CASE
        WHEN lower(choirlevels.level_name) LIKE '%region%' THEN 'region'
        WHEN lower(choirlevels.level_name) LIKE '%congregation%' THEN 'congregation'
        WHEN lower(choirlevels.level_name) LIKE '%district%' THEN 'district'
        WHEN lower(choirlevels.level_name) LIKE '%area%' THEN 'area'
        ELSE attendance.choir_mode
      END
    FROM attendance_registers attendance
    INNER JOIN choirlevels ON attendance.choir_level_id = choirlevels.id
    """)

    execute("""
    UPDATE attendance_registers
    SET choir_mode = 'all'
    WHERE register_scope = 'all'
    """)
  end

  def down do
    execute("""
    UPDATE attendance_registers
    SET choir_mode = 'member'
    WHERE choir_mode IN ('all', 'region', 'congregation', 'district', 'area')
    """)
  end
end
