defmodule NacApp.MinisterService.Minister do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ministers" do
    field :ministry_name, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(minister, attrs) do
    minister
    |> cast(attrs, [:ministry_name, :created_by, :updated_by, :status])
    |> validate_required([:ministry_name, :created_by, :updated_by, :status])
  end
end
