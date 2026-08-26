defmodule NacApp.ChoirGroupService.ChoirGroup do
  use Ecto.Schema
  import Ecto.Changeset

  schema "choirgroups" do
    field :group_name, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(choir_group, attrs) do
    choir_group
    |> cast(attrs, [:group_name, :created_by, :updated_by, :status])
    |> validate_required([:group_name, :created_by, :updated_by, :status])
  end
end
