defmodule NacApp.Apostlearea.Apostleareas do
  use Ecto.Schema
  import Ecto.Changeset

  schema "apostlearea" do
    field :apostlearea_name, :string
    field :apostlearea_code, :string
    field :apostle_name, :integer
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string, default: "D"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(apostleareas, attrs) do
    apostleareas
    |> cast(attrs, [
      :apostlearea_name,
      :apostlearea_code,
      :apostle_name,
      :created_by,
      :updated_by,
      :status
    ])
    |> validate_required([
      :apostlearea_name,
      :apostlearea_code,
      :apostle_name,
      :created_by,
      :status
    ])
  end
end
