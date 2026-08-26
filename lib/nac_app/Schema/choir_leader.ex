defmodule NacApp.ChoirLeaderService.ChoirLeader do
  use Ecto.Schema
  import Ecto.Changeset

  schema "choirleaders" do
    field :choir_group_id, :integer
    field :apostle_area_id, :integer
    field :apostle_district_id, :integer
    field :congrgation_id, :integer
    field :first_name, :string
    field :last_name, :string
    field :position, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(choir_leader, attrs) do
    choir_leader
    |> cast(attrs, [
      :choir_group_id,
      :apostle_area_id,
      :apostle_district_id,
      :congrgation_id,
      :first_name,
      :last_name,
      :position,
      :created_by,
      :updated_by,
      :status
    ])
    |> validate_required([
      :choir_group_id,
      :apostle_area_id,
      :apostle_district_id,
      :congrgation_id,
      :first_name,
      :last_name,
      :position,
      :created_by,
      :updated_by,
      :status
    ])
  end
end
