defmodule NacApp.ApostledistrictService do
  @moduledoc """
  The ApostledistrictService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.ApostledistrictService.ApostleDistrict
  alias NacApp.ApostleSubdistrictService.ApostleSubDistrict
  alias NacApp.CongregationService.Congregation
  alias NacApp.CongrgationRegisterService.CongrgationRegister

  @doc """
  Returns the list of apostledistricts.

  ## Examples

      iex> list_apostledistricts()
      [%ApostleDistrict{}, ...]

  """
  def list_apostledistricts do
    Repo.all(ApostleDistrict)
  end

  def list_active_apostledistricts do
    ApostleDistrict
    |> where([d], d.status in ["A", "active", "Active"])
    |> order_by([d], asc: d.apostledistrict_name)
    |> Repo.all()
  end

  def list_apostledistricts_by_area(area_id) do
    ApostleDistrict
    |> where(
      [district],
      district.apostlearea_id == ^area_id and
        district.status not in ["DEL", "deleted", "Deleted"]
    )
    |> order_by([district], asc: district.apostledistrict_name)
    |> Repo.all()
  end

  def list_choir_register_apostledistricts do
    ApostleDistrict
    |> join(:inner, [d], sd in ApostleSubDistrict, on: sd.district_id == d.id)
    |> join(:inner, [_d, sd], c in Congregation, on: c.subdistrict_id == sd.id)
    |> join(:inner, [_d, _sd, c], r in CongrgationRegister, on: r.congregation_id == c.id)
    |> where(
      [d, _sd, _c, r],
      d.status not in ["DEL", "deleted", "Deleted"] and
        r.status not in ["DEL", "deleted", "Deleted"]
    )
    # |> distinct([d], d.id)
    |> order_by([d], asc: d.apostledistrict_name)
    |> Repo.all()
  end

  def apostledistrict_name_map(ids) do
    ids =
      ids
      |> List.wrap()
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()

    ApostleDistrict
    |> where([d], d.id in ^ids)
    |> select([d], {d.id, d.apostledistrict_name})
    |> Repo.all()
    |> Map.new()
  end

  @doc """
  Gets a single apostle_district.

  Raises `Ecto.NoResultsError` if the Apostle district does not exist.

  ## Examples

      iex> get_apostle_district!(123)
      %ApostleDistrict{}

      iex> get_apostle_district!(456)
      ** (Ecto.NoResultsError)

  """
  def get_apostle_district!(id), do: Repo.get!(ApostleDistrict, id)

  @doc """
  Creates a apostle_district.

  ## Examples

      iex> create_apostle_district(%{field: value})
      {:ok, %ApostleDistrict{}}

      iex> create_apostle_district(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_apostle_district(attrs) do
    %ApostleDistrict{}
    |> ApostleDistrict.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_apostle_district", attrs)
  end

  @doc """
  Updates a apostle_district.

  ## Examples

      iex> update_apostle_district(apostle_district, %{field: new_value})
      {:ok, %ApostleDistrict{}}

      iex> update_apostle_district(apostle_district, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_apostle_district(%ApostleDistrict{} = apostle_district, attrs) do
    apostle_district
    |> ApostleDistrict.changeset(attrs)
    |> Repo.update()
    |> log_result("update_apostle_district", attrs)
  end

  def activate_apostle_district(id, user_id) do
    id
    |> get_apostle_district!()
    |> update_apostle_district(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_apostle_district(id, user_id) do
    id
    |> get_apostle_district!()
    |> update_apostle_district(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_apostle_district(id, user_id) do
    id
    |> get_apostle_district!()
    |> update_apostle_district(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a apostle_district.

  ## Examples

      iex> delete_apostle_district(apostle_district)
      {:ok, %ApostleDistrict{}}

      iex> delete_apostle_district(apostle_district)
      {:error, %Ecto.Changeset{}}

  """
  def delete_apostle_district(%ApostleDistrict{} = apostle_district) do
    Repo.delete(apostle_district)
    |> log_result("delete_apostle_district", apostle_district)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking apostle_district changes.

  ## Examples

      iex> change_apostle_district(apostle_district)
      %Ecto.Changeset{data: %ApostleDistrict{}}

  """
  def change_apostle_district(%ApostleDistrict{} = apostle_district, attrs \\ %{}) do
    ApostleDistrict.changeset(apostle_district, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
