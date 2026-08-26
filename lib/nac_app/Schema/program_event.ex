defmodule NacApp.ProgramEventService.ProgramEvent do
  use Ecto.Schema
  import Ecto.Changeset

  schema "programevent" do
    field :program_code, :string
    field :program_name, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string, default: "D"

    timestamps(type: :utc_datetime)
  end

  def changeset(program_event, attrs) do
    program_event
    |> cast(attrs, [:program_code, :program_name, :created_by, :updated_by, :status])
    |> update_change(:program_code, &normalize_code/1)
    |> update_change(:program_name, &normalize_name/1)
    |> validate_required([:program_code, :program_name, :created_by, :status])
    |> unique_constraint(:program_code)
  end

  defp normalize_code(value) when is_binary(value), do: value |> String.trim() |> String.upcase()
  defp normalize_code(value), do: value

  defp normalize_name(value) when is_binary(value), do: String.trim(value)
  defp normalize_name(value), do: value
end
