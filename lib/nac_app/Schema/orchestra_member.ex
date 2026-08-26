defmodule NacApp.OrchestraMemberService.OrchestraMember do
  use Ecto.Schema
  import Ecto.Changeset

  schema "orchestra_members" do
    field :man_number, :string
    field :member_name, :string
    field :phone_number, :string
    field :district_id, :integer
    field :congregation_id, :integer
    field :area_id, :integer
    field :first_instr, :boolean, default: false
    field :second_instr, :boolean, default: false
    field :third_instr, :boolean, default: false
    field :fouth_instr, :boolean, default: false, source: :fourth_instr
    field :instrument_name, :string
    field :instrument_category, :string
    field :assigned_to, :string
    field :ownership, :string, default: "church"
    field :status, :string, default: "D"
    field :created_by, :integer
    field :updated_by, :integer

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(orchestra_member, attrs) do
    orchestra_member
    |> cast(attrs, [
      :man_number,
      :member_name,
      :phone_number,
      :district_id,
      :congregation_id,
      :area_id,
      :first_instr,
      :second_instr,
      :third_instr,
      :fouth_instr,
      :instrument_name,
      :instrument_category,
      :assigned_to,
      :ownership,
      :status,
      :created_by,
      :updated_by
    ])
    |> validate_required([
      :man_number,
      :member_name,
      :phone_number,
      :district_id,
      :congregation_id,
      :area_id,
      :instrument_name,
      :instrument_category,
      :assigned_to,
      :ownership,
      :status,
      :created_by
    ])
    |> validate_inclusion(:ownership, ["church", "personal"])
  end
end
