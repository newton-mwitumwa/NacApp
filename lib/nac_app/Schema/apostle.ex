defmodule NacApp.ApostleService.Apostle do
  use Ecto.Schema
  import Ecto.Changeset

  schema "apostles" do
    field :apostle_area_id, :integer
    field :apostle_first_name, :string
    field :apostle_last_name, :string
    field :apostle_man_number, :string
    field :ministery_id, :integer
    field :mobile_number, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :islead, :boolean, default: false
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(apostle, attrs) do
    apostle
    |> cast(attrs, [
      :apostle_area_id,
      :apostle_first_name,
      :apostle_last_name,
      :apostle_man_number,
      :ministery_id,
      :mobile_number,
      :created_by,
      :updated_by,
      :islead,
      :status
    ])
    |> validate_required([
      :apostle_area_id,
      :apostle_first_name,
      :apostle_last_name,
      :apostle_man_number,
      :mobile_number,
      :created_by,
      :status
    ])
    |> validate_format(:apostle_man_number, ~r/^\d{6}$/)
  end
end
