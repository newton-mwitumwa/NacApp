defmodule NacApp.OrchestraInstrumentService.OrchestraInstrument do
  use Ecto.Schema
  import Ecto.Changeset

  schema "orchestra_instruments" do
    field :asset_tag, :string
    field :instrument_name, :string
    field :model, :string
    field :serial_number, :string
    field :condition, :string
    field :status, :string, default: "D"
    field :congregation_id, :integer
    field :department, :string
    field :updated_by, :integer
    field :created_by, :integer
    field :given_to, :string
    field :ownership, :string, default: "church"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(orchestra_instrument, attrs) do
    orchestra_instrument
    |> cast(attrs, [
      :asset_tag,
      :instrument_name,
      :model,
      :serial_number,
      :condition,
      :status,
      :congregation_id,
      :department,
      :updated_by,
      :created_by,
      :given_to,
      :ownership
    ])
    |> validate_required([
      :asset_tag,
      :instrument_name,
      :condition,
      :status,
      :congregation_id,
      :department,
      :created_by,
      :ownership
    ])
    |> validate_inclusion(:ownership, ["church", "church_member"])
  end
end
