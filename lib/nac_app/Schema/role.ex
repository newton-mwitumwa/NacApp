defmodule NacApp.RoleService.Role do
  use Ecto.Schema
  import Ecto.Changeset

  schema "roles" do
    field :is_stuff, :string
    field :role_name, :string
    field :rights, :map
    field :role, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string, default: "D"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(role, attrs) do
    role
    |> cast(attrs, [:is_stuff, :role_name, :rights, :role, :created_by, :updated_by, :status])
    |> validate_required([:is_stuff, :role_name, :role, :created_by, :status])
  end
end
