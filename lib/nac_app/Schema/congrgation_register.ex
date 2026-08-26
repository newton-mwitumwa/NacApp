defmodule NacApp.CongrgationRegisterService.CongrgationRegister do
  use Ecto.Schema
  import Ecto.Changeset

  schema "congrgationregisters" do
    field :congregation_id, :integer
    field :first_name, :string
    field :last_name, :string
    field :mobile_number, :string
    field :choir_category, :string
    field :choir_group, :string
    field :choir_level_id, :integer
    field :choir_level_ids, :string
    field :choir_level_ids_list, {:array, :string}, virtual: true
    field :member_number, :string
    field :transfer_status, :string, default: "available"
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string, default: "D"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(congrgation_register, attrs) do
    congrgation_register
    |> cast(attrs, [
      :congregation_id,
      :first_name,
      :last_name,
      :mobile_number,
      :choir_category,
      :choir_group,
      :choir_level_id,
      :choir_level_ids,
      :choir_level_ids_list,
      :member_number,
      :transfer_status,
      :created_by,
      :updated_by,
      :status
    ])
    |> validate_required([
      :congregation_id,
      :first_name,
      :last_name,
      :mobile_number,
      :choir_category,
      :choir_group,
      :created_by,
      :status
    ])
    |> validate_format(:member_number, ~r/^\d+$/, message: "must contain digits only")
    |> validate_length(:member_number, is: 6)
    |> normalize_choir_level_ids()
  end

  defp normalize_choir_level_ids(changeset) do
    case get_change(changeset, :choir_level_ids_list) do
      nil ->
        changeset

      values ->
        ids =
          values
          |> List.wrap()
          |> Enum.map(&to_string/1)
          |> Enum.map(&String.trim/1)
          |> Enum.reject(&(&1 == ""))
          |> Enum.uniq()

        changeset
        |> put_change(:choir_level_ids, Enum.join(ids, ","))
        |> maybe_put_primary_choir_level_id(ids)
    end
  end

  defp maybe_put_primary_choir_level_id(changeset, [id | _ids]) do
    case Integer.parse(id) do
      {id, ""} -> put_change(changeset, :choir_level_id, id)
      _ -> changeset
    end
  end

  defp maybe_put_primary_choir_level_id(changeset, _ids) do
    put_change(changeset, :choir_level_id, nil)
  end
end
