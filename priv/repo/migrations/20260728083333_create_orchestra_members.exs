defmodule NacApp.Repo.Migrations.CreateOrchestraMembers do
  use Ecto.Migration

  def change do
    create table(:orchestra_members) do
      add :man_number, :string
      add :member_name, :string
      add :phone_number, :string
      add :district_id, :integer
      add :congregation_id, :integer
      add :area_id, :integer
      add :first_instr, :boolean, default: false, null: false
      add :second_instr, :boolean, default: false, null: false
      add :third_instr, :boolean, default: false, null: false
      add :fourth_instr, :boolean, default: false, null: false
      add :instrument_name, :string
      add :instrument_category, :string
      add :status, :string, default: "D"
      add :created_by, :integer
      add :updated_by, :integer

      timestamps(type: :utc_datetime)
    end

    create index(:orchestra_members, [:man_number])
    create index(:orchestra_members, [:district_id])
    create index(:orchestra_members, [:congregation_id])
    create index(:orchestra_members, [:area_id])
  end
end
