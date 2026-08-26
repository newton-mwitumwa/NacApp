defmodule NacApp.ApostledistrictService.ApostleDistrict do
  use Ecto.Schema
  import Ecto.Changeset

  schema "apostledistricts" do
    field :apostlearea_id, :integer
    field :apostledistrict_name, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string, default: "D"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(apostle_district, attrs) do
    apostle_district
    |> cast(attrs, [:apostlearea_id, :apostledistrict_name, :created_by, :updated_by, :status])
    |> validate_required([
      :apostlearea_id,
      :apostledistrict_name,
      :created_by,
      :status
    ])
  end
end
