defmodule NacApp.ChoirGroupService do
  @moduledoc """
  The ChoirGroupService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.ChoirGroupService.ChoirGroup

  @doc """
  Returns the list of choirgroups.

  ## Examples

      iex> list_choirgroups()
      [%ChoirGroup{}, ...]

  """
  def list_choirgroups do
    Repo.all(ChoirGroup)
  end

  @doc """
  Gets a single choir_group.

  Raises `Ecto.NoResultsError` if the Choir group does not exist.

  ## Examples

      iex> get_choir_group!(123)
      %ChoirGroup{}

      iex> get_choir_group!(456)
      ** (Ecto.NoResultsError)

  """
  def get_choir_group!(id), do: Repo.get!(ChoirGroup, id)

  @doc """
  Creates a choir_group.

  ## Examples

      iex> create_choir_group(%{field: value})
      {:ok, %ChoirGroup{}}

      iex> create_choir_group(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_choir_group(attrs) do
    %ChoirGroup{}
    |> ChoirGroup.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_choir_group", attrs)
  end

  @doc """
  Updates a choir_group.

  ## Examples

      iex> update_choir_group(choir_group, %{field: new_value})
      {:ok, %ChoirGroup{}}

      iex> update_choir_group(choir_group, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_choir_group(%ChoirGroup{} = choir_group, attrs) do
    choir_group
    |> ChoirGroup.changeset(attrs)
    |> Repo.update()
    |> log_result("update_choir_group", attrs)
  end

  def activate_choir_group(id, user_id) do
    id
    |> get_choir_group!()
    |> update_choir_group(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_choir_group(id, user_id) do
    id
    |> get_choir_group!()
    |> update_choir_group(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_choir_group(id, user_id) do
    id
    |> get_choir_group!()
    |> update_choir_group(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a choir_group.

  ## Examples

      iex> delete_choir_group(choir_group)
      {:ok, %ChoirGroup{}}

      iex> delete_choir_group(choir_group)
      {:error, %Ecto.Changeset{}}

  """
  def delete_choir_group(%ChoirGroup{} = choir_group) do
    Repo.delete(choir_group)
    |> log_result("delete_choir_group", choir_group)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking choir_group changes.

  ## Examples

      iex> change_choir_group(choir_group)
      %Ecto.Changeset{data: %ChoirGroup{}}

  """
  def change_choir_group(%ChoirGroup{} = choir_group, attrs \\ %{}) do
    ChoirGroup.changeset(choir_group, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
