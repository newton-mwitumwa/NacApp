defmodule NacApp.ApostleSubdistrictService.ApostleSubDistrict do
  use Ecto.Schema
  import Ecto.Changeset

  schema "apostlesubdistricts" do
    field :district_id, :integer
    field :subdistrict_name, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(apostle_sub_district, attrs) do
    apostle_sub_district
    |> cast(attrs, [:district_id, :subdistrict_name, :created_by, :updated_by, :status])
    |> validate_required([:district_id, :subdistrict_name, :created_by, :status])
  end
end
