defmodule NacApp.AttendanceRegisterService.AttendanceRegister do
  use Ecto.Schema
  import Ecto.Changeset

  @attendance_statuses ~w(present missed)
  @choir_modes ~w(member all region area district congregation)

  schema "attendance_registers" do
    field :congrgation_register_id, :integer
    field :program_event_id, :integer
    field :practice_date, :date
    field :attendance_status, :string
    field :missed_reason, :string
    field :notes, :string
    field :register_scope, :string, default: "member"
    field :choir_mode, :string, default: "member"
    field :choir_level_id, :integer
    field :congregation_id, :integer
    field :region_id, :integer
    field :area_id, :integer
    field :district_id, :integer
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string, default: "A"

    timestamps(type: :utc_datetime)
  end

  def changeset(attendance_register, attrs) do
    attendance_register
    |> cast(attrs, [
      :congrgation_register_id,
      :program_event_id,
      :practice_date,
      :attendance_status,
      :missed_reason,
      :notes,
      :register_scope,
      :choir_mode,
      :choir_level_id,
      :congregation_id,
      :region_id,
      :area_id,
      :district_id,
      :created_by,
      :updated_by,
      :status
    ])
    |> validate_required([
      :congrgation_register_id,
      :program_event_id,
      :practice_date,
      :attendance_status,
      :created_by,
      :status
    ])
    |> validate_inclusion(:attendance_status, @attendance_statuses)
    |> validate_inclusion(:choir_mode, @choir_modes)
    |> validate_missed_reason()
    |> unique_constraint(
      [
        :congrgation_register_id,
        :practice_date,
        :register_scope,
        :choir_level_id,
        :program_event_id
      ],
      name: :attendance_registers_member_date_scope_level_program_index,
      message: "has already been captured for this program, choir level, and practice date"
    )
  end

  defp validate_missed_reason(changeset) do
    if get_field(changeset, :attendance_status) == "missed" do
      validate_required(changeset, [:missed_reason])
    else
      put_change(changeset, :missed_reason, nil)
    end
  end
end
