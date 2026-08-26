defmodule NacApp.LogsService.Log do
  use Ecto.Schema
  import Ecto.Changeset

  schema "logs" do
    field :activity, :string
    field :description, :string
    field :ip_address, :string
    field :user_id, :string
    field :os_type, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(log, attrs) do
    log
    |> cast(attrs, [:activity, :description, :ip_address, :user_id, :os_type])
    |> validate_required([:activity, :description, :ip_address, :user_id, :os_type])
  end
end
