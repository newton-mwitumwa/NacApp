defmodule NacApp.SiteSettings.SiteSetting do
  use Ecto.Schema
  import Ecto.Changeset

  schema "site_settings" do
    field :key, :string
    field :value, :string, default: "false"
    field :created_by, :integer
    field :updated_by, :integer

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(site_setting, attrs) do
    site_setting
    |> cast(attrs, [:key, :value, :created_by, :updated_by])
    |> validate_required([:key, :value])
    |> unique_constraint(:key)
  end
end
