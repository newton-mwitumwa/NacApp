defmodule NacApp.Repo.Migrations.NormalizeOrchestraMemberInstrChecklist do
  use Ecto.Migration

  def up do
    normalize_column(:first_instr)
    normalize_column(:second_instr)
    normalize_column(:third_instr)
    normalize_column(:fourth_instr)
  end

  def down do
    alter table(:orchestra_members) do
      modify :first_instr, :string
      modify :second_instr, :string
      modify :third_instr, :string
      modify :fourth_instr, :string
    end
  end

  defp normalize_column(column) do
    execute("""
    UPDATE orchestra_members
    SET #{column} = CASE
      WHEN #{column} IN ('true', 'TRUE', 'True', '1', 'yes', 'YES', 'Yes', 'Selected') THEN '1'
      ELSE '0'
    END
    """)

    alter table(:orchestra_members) do
      modify column, :boolean, default: false, null: false
    end
  end
end
