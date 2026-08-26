defmodule NacApp.ApostleSubdistrictService do
  @moduledoc """
  The ApostleSubdistrictService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.ApostleSubdistrictService.ApostleSubDistrict

  @doc """
  Returns the list of apostlesubdistricts.

  ## Examples

      iex> list_apostlesubdistricts()
      [%ApostleSubDistrict{}, ...]

  """
  def list_apostlesubdistricts do
    Repo.all(ApostleSubDistrict)
  end

  def list_active_apostlesubdistricts do
    ApostleSubDistrict
    |> where([s], s.status in ["A", "active", "Active"])
    |> order_by([s], asc: s.subdistrict_name)
    |> Repo.all()
  end

  def apostlesubdistrict_name_map(ids) do
    ids =
      ids
      |> List.wrap()
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()

    ApostleSubDistrict
    |> where([s], s.id in ^ids)
    |> select([s], {s.id, s.subdistrict_name})
    |> Repo.all()
    |> Map.new()
  end

  @doc """
  Gets a single apostle_sub_district.

  Raises `Ecto.NoResultsError` if the Apostle sub district does not exist.

  ## Examples

      iex> get_apostle_sub_district!(123)
      %ApostleSubDistrict{}

      iex> get_apostle_sub_district!(456)
      ** (Ecto.NoResultsError)

  """
  def get_apostle_sub_district!(id), do: Repo.get!(ApostleSubDistrict, id)

  @doc """
  Creates a apostle_sub_district.

  ## Examples

      iex> create_apostle_sub_district(%{field: value})
      {:ok, %ApostleSubDistrict{}}

      iex> create_apostle_sub_district(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_apostle_sub_district(attrs) do
    %ApostleSubDistrict{}
    |> ApostleSubDistrict.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_apostle_sub_district", attrs)
  end

  @doc """
  Updates a apostle_sub_district.

  ## Examples

      iex> update_apostle_sub_district(apostle_sub_district, %{field: new_value})
      {:ok, %ApostleSubDistrict{}}

      iex> update_apostle_sub_district(apostle_sub_district, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_apostle_sub_district(%ApostleSubDistrict{} = apostle_sub_district, attrs) do
    apostle_sub_district
    |> ApostleSubDistrict.changeset(attrs)
    |> Repo.update()
    |> log_result("update_apostle_sub_district", attrs)
  end

  def activate_apostle_sub_district(id, user_id) do
    id
    |> get_apostle_sub_district!()
    |> update_apostle_sub_district(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_apostle_sub_district(id, user_id) do
    id
    |> get_apostle_sub_district!()
    |> update_apostle_sub_district(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_apostle_sub_district(id, user_id) do
    id
    |> get_apostle_sub_district!()
    |> update_apostle_sub_district(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a apostle_sub_district.

  ## Examples

      iex> delete_apostle_sub_district(apostle_sub_district)
      {:ok, %ApostleSubDistrict{}}

      iex> delete_apostle_sub_district(apostle_sub_district)
      {:error, %Ecto.Changeset{}}

  """
  def delete_apostle_sub_district(%ApostleSubDistrict{} = apostle_sub_district) do
    Repo.delete(apostle_sub_district)
    |> log_result("delete_apostle_sub_district", apostle_sub_district)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking apostle_sub_district changes.

  ## Examples

      iex> change_apostle_sub_district(apostle_sub_district)
      %Ecto.Changeset{data: %ApostleSubDistrict{}}

  """
  def change_apostle_sub_district(%ApostleSubDistrict{} = apostle_sub_district, attrs \\ %{}) do
    ApostleSubDistrict.changeset(apostle_sub_district, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
