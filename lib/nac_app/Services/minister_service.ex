defmodule NacApp.MinisterService do
  @moduledoc """
  The MinisterService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.MinisterService.Minister

  @doc """
  Returns the list of ministers.

  ## Examples

      iex> list_ministers()
      [%Minister{}, ...]

  """
  def list_ministers do
    Repo.all(Minister)
  end

  def count_visible_ministers do
    Minister
    |> where([m], m.status not in ["DEL", "deleted", "Deleted"])
    |> Repo.aggregate(:count, :id)
  end

  def list_active_ministers do
    Minister
    |> where([m], m.status in ["A", "active", "Active"])
    |> order_by([m], asc: m.ministry_name)
    |> Repo.all()
  end

  def minister_name_map(ids) do
    ids =
      ids
      |> List.wrap()
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()

    Minister
    |> where([m], m.id in ^ids)
    |> select([m], {m.id, m.ministry_name})
    |> Repo.all()
    |> Map.new()
  end

  @doc """
  Gets a single minister.

  Raises `Ecto.NoResultsError` if the Minister does not exist.

  ## Examples

      iex> get_minister!(123)
      %Minister{}

      iex> get_minister!(456)
      ** (Ecto.NoResultsError)

  """
  def get_minister!(id), do: Repo.get!(Minister, id)

  @doc """
  Creates a minister.

  ## Examples

      iex> create_minister(%{field: value})
      {:ok, %Minister{}}

      iex> create_minister(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_minister(attrs) do
    %Minister{}
    |> Minister.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_minister", attrs)
  end

  @doc """
  Updates a minister.

  ## Examples

      iex> update_minister(minister, %{field: new_value})
      {:ok, %Minister{}}

      iex> update_minister(minister, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_minister(%Minister{} = minister, attrs) do
    minister
    |> Minister.changeset(attrs)
    |> Repo.update()
    |> log_result("update_minister", attrs)
  end

  def activate_minister(id, user_id) do
    id
    |> get_minister!()
    |> update_minister(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_minister(id, user_id) do
    id
    |> get_minister!()
    |> update_minister(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_minister(id, user_id) do
    id
    |> get_minister!()
    |> update_minister(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a minister.

  ## Examples

      iex> delete_minister(minister)
      {:ok, %Minister{}}

      iex> delete_minister(minister)
      {:error, %Ecto.Changeset{}}

  """
  def delete_minister(%Minister{} = minister) do
    Repo.delete(minister)
    |> log_result("delete_minister", minister)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking minister changes.

  ## Examples

      iex> change_minister(minister)
      %Ecto.Changeset{data: %Minister{}}

  """
  def change_minister(%Minister{} = minister, attrs \\ %{}) do
    Minister.changeset(minister, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
