defmodule NacApp.CongregationService do
  @moduledoc """
  The CongregationService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.ApostledistrictService.ApostleDistrict
  alias NacApp.ApostleSubdistrictService.ApostleSubDistrict
  alias NacApp.CongregationService.Congregation

  @doc """
  Returns the list of congregations.

  ## Examples

      iex> list_congregations()
      [%Congregation{}, ...]

  """
  def list_congregations do
    Repo.all(Congregation)
  end

  def list_active_congregations do
    Congregation
    |> where([c], c.status in ["A", "active", "Active"])
    |> order_by([c], asc: c.congrgation_name)
    |> Repo.all()
  end

  def list_congregations_by_district(district_id) do
    Congregation
    |> join(:inner, [congregation], subdistrict in ApostleSubDistrict,
      on: congregation.subdistrict_id == subdistrict.id
    )
    |> where(
      [congregation, subdistrict],
      subdistrict.district_id == ^district_id and
        congregation.status not in ["DEL", "deleted", "Deleted"]
    )
    |> order_by([congregation], asc: congregation.congrgation_name)
    |> Repo.all()
  end

  def congregation_location(congregation_id) do
    Congregation
    |> join(:inner, [congregation], subdistrict in ApostleSubDistrict,
      on: congregation.subdistrict_id == subdistrict.id
    )
    |> join(:inner, [_congregation, subdistrict], district in ApostleDistrict,
      on: district.id == subdistrict.district_id
    )
    |> where([congregation], congregation.id == ^congregation_id)
    |> select([congregation, _subdistrict, district], %{
      congregation_id: congregation.id,
      district_id: district.id,
      area_id: district.apostlearea_id
    })
    |> Repo.one()
  end

  def congregation_name_map(ids) do
    ids =
      ids
      |> List.wrap()
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()

    Congregation
    |> where([c], c.id in ^ids)
    |> select([c], {c.id, c.congrgation_name})
    |> Repo.all()
    |> Map.new()
  end

  @doc """
  Gets a single congregation.

  Raises `Ecto.NoResultsError` if the Congregation does not exist.

  ## Examples

      iex> get_congregation!(123)
      %Congregation{}

      iex> get_congregation!(456)
      ** (Ecto.NoResultsError)

  """
  def get_congregation!(id), do: Repo.get!(Congregation, id)

  @doc """
  Creates a congregation.

  ## Examples

      iex> create_congregation(%{field: value})
      {:ok, %Congregation{}}

      iex> create_congregation(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_congregation(attrs) do
    %Congregation{}
    |> Congregation.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_congregation", attrs)
  end

  @doc """
  Updates a congregation.

  ## Examples

      iex> update_congregation(congregation, %{field: new_value})
      {:ok, %Congregation{}}

      iex> update_congregation(congregation, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_congregation(%Congregation{} = congregation, attrs) do
    congregation
    |> Congregation.changeset(attrs)
    |> Repo.update()
    |> log_result("update_congregation", attrs)
  end

  def activate_congregation(id, user_id) do
    id
    |> get_congregation!()
    |> update_congregation(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_congregation(id, user_id) do
    id
    |> get_congregation!()
    |> update_congregation(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_congregation(id, user_id) do
    id
    |> get_congregation!()
    |> update_congregation(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a congregation.

  ## Examples

      iex> delete_congregation(congregation)
      {:ok, %Congregation{}}

      iex> delete_congregation(congregation)
      {:error, %Ecto.Changeset{}}

  """
  def delete_congregation(%Congregation{} = congregation) do
    Repo.delete(congregation)
    |> log_result("delete_congregation", congregation)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking congregation changes.

  ## Examples

      iex> change_congregation(congregation)
      %Ecto.Changeset{data: %Congregation{}}

  """
  def change_congregation(%Congregation{} = congregation, attrs \\ %{}) do
    Congregation.changeset(congregation, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
