defmodule NacApp.ChoirLevelRegisterService do
  @moduledoc """
  The ChoirLevelRegisterService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.ChoirLevelRegisterService.ChoirLevel

  @doc """
  Returns the list of choirlevels.

  ## Examples

      iex> list_choirlevels()
      [%ChoirLevel{}, ...]

  """
  def list_choirlevels do
    Repo.all(ChoirLevel)
  end

  def list_active_choirlevels do
    ChoirLevel
    |> where([c], c.status in ["A", "active", "Active"])
    |> order_by([c], asc: c.level_name)
    |> Repo.all()
  end

  def choir_level_name_map(ids) do
    ids =
      ids
      |> List.wrap()
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()

    ChoirLevel
    |> where([c], c.id in ^ids)
    |> select([c], {c.id, c.level_name})
    |> Repo.all()
    |> Map.new()
  end

  @doc """
  Gets a single choir_level.

  Raises `Ecto.NoResultsError` if the Choir level does not exist.

  ## Examples

      iex> get_choir_level!(123)
      %ChoirLevel{}

      iex> get_choir_level!(456)
      ** (Ecto.NoResultsError)

  """
  def get_choir_level!(id), do: Repo.get!(ChoirLevel, id)

  @doc """
  Creates a choir_level.

  ## Examples

      iex> create_choir_level(%{field: value})
      {:ok, %ChoirLevel{}}

      iex> create_choir_level(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_choir_level(attrs) do
    %ChoirLevel{}
    |> ChoirLevel.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_choir_level", attrs)
  end

  @doc """
  Updates a choir_level.

  ## Examples

      iex> update_choir_level(choir_level, %{field: new_value})
      {:ok, %ChoirLevel{}}

      iex> update_choir_level(choir_level, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_choir_level(%ChoirLevel{} = choir_level, attrs) do
    choir_level
    |> ChoirLevel.changeset(attrs)
    |> Repo.update()
    |> log_result("update_choir_level", attrs)
  end

  def activate_choir_level(id, user_id) do
    id
    |> get_choir_level!()
    |> update_choir_level(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_choir_level(id, user_id) do
    id
    |> get_choir_level!()
    |> update_choir_level(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_choir_level(id, user_id) do
    id
    |> get_choir_level!()
    |> update_choir_level(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a choir_level.

  ## Examples

      iex> delete_choir_level(choir_level)
      {:ok, %ChoirLevel{}}

      iex> delete_choir_level(choir_level)
      {:error, %Ecto.Changeset{}}

  """
  def delete_choir_level(%ChoirLevel{} = choir_level) do
    Repo.delete(choir_level)
    |> log_result("delete_choir_level", choir_level)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking choir_level changes.

  ## Examples

      iex> change_choir_level(choir_level)
      %Ecto.Changeset{data: %ChoirLevel{}}

  """
  def change_choir_level(%ChoirLevel{} = choir_level, attrs \\ %{}) do
    ChoirLevel.changeset(choir_level, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
