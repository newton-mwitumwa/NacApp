defmodule NacApp.ChoirLevelRegisterService.ChoirLevel do
  use Ecto.Schema
  import Ecto.Changeset

  schema "choirlevels" do
    field :level_name, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string, default: "D"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(choir_level, attrs) do
    choir_level
    |> cast(attrs, [:level_name, :created_by, :updated_by, :status])
    |> validate_required([:level_name, :created_by, :status])
  end
end
