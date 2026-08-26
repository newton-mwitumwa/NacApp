defmodule NacApp.CongrgationRegisterService do
  @moduledoc """
  The CongrgationRegisterService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.ChoirLevelRegisterService
  alias NacApp.LogsService
  alias NacApp.Apostlearea.Apostleareas
  alias NacApp.ApostledistrictService.ApostleDistrict
  alias NacApp.ApostleSubdistrictService.ApostleSubDistrict
  alias NacApp.ChurchRegisterService.ChurchRegister
  alias NacApp.CongregationService.Congregation
  alias NacApp.CongrgationRegisterService.CongrgationRegister
  alias NacApp.MemberNumber

  @doc """
  Returns the list of congrgationregisters.

  ## Examples

      iex> list_congrgationregisters()
      [%CongrgationRegister{}, ...]

  """
  def list_congrgationregisters do
    Repo.all(CongrgationRegister)
  end

  def list_visible_congrgationregisters do
    CongrgationRegister
    |> where([register], register.status != "DEL")
    |> Repo.all()
  end

  def count_visible_congrgationregisters do
    CongrgationRegister
    |> where([register], register.status not in ["DEL", "deleted", "Deleted"])
    |> Repo.aggregate(:count, :id)
  end

  def membership_counts_by_location("region") do
    [%{id: "region", name: "Region", count: count_visible_congrgationregisters()}]
  end

  def membership_counts_by_location("area") do
    Apostleareas
    |> join(:inner, [area], district in ApostleDistrict, on: district.apostlearea_id == area.id)
    |> join(:inner, [_area, district], subdistrict in ApostleSubDistrict,
      on: subdistrict.district_id == district.id
    )
    |> join(:inner, [_area, _district, subdistrict], congregation in Congregation,
      on: congregation.subdistrict_id == subdistrict.id
    )
    |> join(
      :inner,
      [_area, _district, _subdistrict, congregation],
      register in CongrgationRegister,
      on: register.congregation_id == congregation.id
    )
    |> visible_location_counts(:apostlearea_name)
  end

  def membership_counts_by_location("district") do
    ApostleDistrict
    |> join(:inner, [district], subdistrict in ApostleSubDistrict,
      on: subdistrict.district_id == district.id
    )
    |> join(:inner, [_district, subdistrict], congregation in Congregation,
      on: congregation.subdistrict_id == subdistrict.id
    )
    |> join(:inner, [_district, _subdistrict, congregation], register in CongrgationRegister,
      on: register.congregation_id == congregation.id
    )
    |> visible_location_counts(:apostledistrict_name)
  end

  def membership_counts_by_location("congregation") do
    Congregation
    |> join(:inner, [congregation], register in CongrgationRegister,
      on: register.congregation_id == congregation.id
    )
    |> visible_location_counts(:congrgation_name)
  end

  def membership_counts_by_location(_level), do: membership_counts_by_location("area")

  def list_region_choir_registers do
    list_visible_congrgationregisters()
    |> filter_registers_by_level(["region"])
  end

  # NacApp.CongrgationRegisterService.list_area_choir_registers
  @spec list_area_choir_registers() :: list()
  def list_area_choir_registers do
    list_visible_congrgationregisters()
    |> filter_registers_by_level(["area", "apostle area"])
  end

  def list_district_choir_registers do
    list_visible_congrgationregisters()
    |> filter_registers_by_level(["district", "apostle district"])
  end

  def list_congregation_choir_registers do
    list_visible_congrgationregisters()
    |> filter_registers_by_level(["congregation"])
  end

  def list_visible_congrgationregisters_by_choir_level(choir_level_id) do
    choir_level_id = normalize_choir_level_id(choir_level_id)

    list_visible_congrgationregisters()
    |> Enum.filter(fn register ->
      choir_level_id in choir_level_ids(register)
    end)
  end

  @doc """
  Gets a single congrgation_register.

  Raises `Ecto.NoResultsError` if the Congrgation register does not exist.

  ## Examples

      iex> get_congrgation_register!(123)
      %CongrgationRegister{}

      iex> get_congrgation_register!(456)
      ** (Ecto.NoResultsError)

  """
  def get_congrgation_register!(id), do: Repo.get!(CongrgationRegister, id)

  def get_visible_congrgation_register_by_member_number(member_number) do
    normalized_member_number = member_number |> to_string() |> String.trim()

    CongrgationRegister
    |> where(
      [register],
      register.member_number == ^normalized_member_number and
        register.status not in ["DEL", "deleted", "Deleted"]
    )
    |> Repo.one()
  end

  @doc """
  Creates a congrgation_register.

  ## Examples

      iex> create_congrgation_register(%{field: value})
      {:ok, %CongrgationRegister{}}

      iex> create_congrgation_register(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_congrgation_register(attrs) do
    %CongrgationRegister{}
    |> CongrgationRegister.changeset(put_generated_member_number(attrs))
    |> Repo.insert()
    |> log_result("create_congrgation_register", attrs)
  end

  @doc """
  Updates a congrgation_register.

  ## Examples

      iex> update_congrgation_register(congrgation_register, %{field: new_value})
      {:ok, %CongrgationRegister{}}

      iex> update_congrgation_register(congrgation_register, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_congrgation_register(%CongrgationRegister{} = congrgation_register, attrs) do
    congrgation_register
    |> CongrgationRegister.changeset(ignore_member_number(attrs))
    |> Repo.update()
    |> log_result("update_congrgation_register", attrs)
  end

  def activate_congrgation_register(id, user_id) do
    id
    |> get_congrgation_register!()
    |> update_congrgation_register(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_congrgation_register(id, user_id) do
    id
    |> get_congrgation_register!()
    |> update_congrgation_register(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_congrgation_register(id, user_id) do
    id
    |> get_congrgation_register!()
    |> update_congrgation_register(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a congrgation_register.

  ## Examples

      iex> delete_congrgation_register(congrgation_register)
      {:ok, %CongrgationRegister{}}

      iex> delete_congrgation_register(congrgation_register)
      {:error, %Ecto.Changeset{}}

  """
  def delete_congrgation_register(%CongrgationRegister{} = congrgation_register) do
    Repo.delete(congrgation_register)
    |> log_result("delete_congrgation_register", congrgation_register)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking congrgation_register changes.

  ## Examples

      iex> change_congrgation_register(congrgation_register)
      %Ecto.Changeset{data: %CongrgationRegister{}}

  """
  def change_congrgation_register(%CongrgationRegister{} = congrgation_register, attrs \\ %{}) do
    CongrgationRegister.changeset(congrgation_register, attrs)
  end

  defp put_generated_member_number(attrs) do
    attrs
    |> ignore_member_number()
    |> put_member_number(MemberNumber.next([ChurchRegister, CongrgationRegister]))
  end

  defp ignore_member_number(attrs) do
    attrs
    |> Map.delete(:member_number)
    |> Map.delete("member_number")
  end

  defp put_member_number(attrs, member_number) do
    if Enum.all?(Map.keys(attrs), &is_binary/1) do
      Map.put(attrs, "member_number", member_number)
    else
      Map.put(attrs, :member_number, member_number)
    end
  end

  defp filter_registers_by_level(registers, expected_levels) do
    choir_level_names =
      registers
      |> Enum.flat_map(&choir_level_ids/1)
      |> ChoirLevelRegisterService.choir_level_name_map()

    Enum.filter(registers, fn register ->
      register
      |> choir_level_ids()
      |> Enum.map(&Map.get(choir_level_names, &1, ""))
      |> Enum.any?(&level_matches?(&1, expected_levels))
    end)
  end

  defp choir_level_ids(register) do
    ids =
      case Map.get(register, :choir_level_ids) do
        nil -> Map.get(register, :choir_level_id)
        "" -> Map.get(register, :choir_level_id)
        value -> value
      end

    parse_choir_level_ids(ids)
  end

  defp parse_choir_level_ids(nil), do: []

  defp parse_choir_level_ids(values) when is_list(values) do
    values
    |> Enum.flat_map(&parse_choir_level_ids/1)
    |> Enum.uniq()
  end

  defp parse_choir_level_ids(value) do
    value
    |> to_string()
    |> String.split(",", trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.map(&parse_integer_string/1)
    |> Enum.reject(&is_nil/1)
    |> Enum.uniq()
  end

  defp parse_integer_string(value) do
    case Integer.parse(value) do
      {id, ""} -> id
      _ -> nil
    end
  end

  defp normalize_choir_level_id(value) when is_integer(value), do: value

  defp normalize_choir_level_id(value) do
    case Integer.parse(to_string(value)) do
      {id, ""} -> id
      _ -> nil
    end
  end

  defp level_matches?(level_name, expected_levels) do
    level_name = normalize_level_name(level_name)

    level_name == "all" or
      Enum.any?(expected_levels, fn expected_level ->
        String.contains?(level_name, normalize_level_name(expected_level))
      end)
  end

  defp normalize_level_name(value) do
    value
    |> to_string()
    |> String.downcase()
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end

  defp visible_location_counts(query, name_field) do
    query
    |> where(
      [location, ..., register],
      location.status not in ["DEL", "deleted", "Deleted"] and
        register.status not in ["DEL", "deleted", "Deleted"]
    )
    |> group_by([location, ..., _register], [location.id, field(location, ^name_field)])
    |> order_by([location, ..., register],
      desc: count(register.id),
      asc: field(location, ^name_field)
    )
    |> select([location, ..., register], %{
      id: location.id,
      name: field(location, ^name_field),
      count: count(register.id)
    })
    |> Repo.all()
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
