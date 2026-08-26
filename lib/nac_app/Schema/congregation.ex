defmodule NacApp.CongregationService.Congregation do
  use Ecto.Schema
  import Ecto.Changeset

  schema "congregations" do
    field :subdistrict_id, :integer
    field :congrgation_name, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string, default: "D"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(congregation, attrs) do
    congregation
    |> cast(attrs, [:subdistrict_id, :congrgation_name, :created_by, :updated_by, :status])
    |> validate_required([:subdistrict_id, :congrgation_name, :created_by, :status])
  end
end
