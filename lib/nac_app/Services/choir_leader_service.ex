defmodule NacApp.ChoirLeaderService do
  @moduledoc """
  The ChoirLeaderService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.ChoirLeaderService.ChoirLeader

  @doc """
  Returns the list of choirleaders.

  ## Examples

      iex> list_choirleaders()
      [%ChoirLeader{}, ...]

  """
  def list_choirleaders do
    Repo.all(ChoirLeader)
  end

  def count_visible_choirleaders do
    ChoirLeader
    |> where([leader], leader.status not in ["DEL", "deleted", "Deleted"])
    |> Repo.aggregate(:count, :id)
  end

  @doc """
  Gets a single choir_leader.

  Raises `Ecto.NoResultsError` if the Choir leader does not exist.

  ## Examples

      iex> get_choir_leader!(123)
      %ChoirLeader{}

      iex> get_choir_leader!(456)
      ** (Ecto.NoResultsError)

  """
  def get_choir_leader!(id), do: Repo.get!(ChoirLeader, id)

  @doc """
  Creates a choir_leader.

  ## Examples

      iex> create_choir_leader(%{field: value})
      {:ok, %ChoirLeader{}}

      iex> create_choir_leader(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_choir_leader(attrs) do
    %ChoirLeader{}
    |> ChoirLeader.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_choir_leader", attrs)
  end

  @doc """
  Updates a choir_leader.

  ## Examples

      iex> update_choir_leader(choir_leader, %{field: new_value})
      {:ok, %ChoirLeader{}}

      iex> update_choir_leader(choir_leader, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_choir_leader(%ChoirLeader{} = choir_leader, attrs) do
    choir_leader
    |> ChoirLeader.changeset(attrs)
    |> Repo.update()
    |> log_result("update_choir_leader", attrs)
  end

  def activate_choir_leader(id, user_id) do
    id
    |> get_choir_leader!()
    |> update_choir_leader(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_choir_leader(id, user_id) do
    id
    |> get_choir_leader!()
    |> update_choir_leader(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_choir_leader(id, user_id) do
    id
    |> get_choir_leader!()
    |> update_choir_leader(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a choir_leader.

  ## Examples

      iex> delete_choir_leader(choir_leader)
      {:ok, %ChoirLeader{}}

      iex> delete_choir_leader(choir_leader)
      {:error, %Ecto.Changeset{}}

  """
  def delete_choir_leader(%ChoirLeader{} = choir_leader) do
    Repo.delete(choir_leader)
    |> log_result("delete_choir_leader", choir_leader)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking choir_leader changes.

  ## Examples

      iex> change_choir_leader(choir_leader)
      %Ecto.Changeset{data: %ChoirLeader{}}

  """
  def change_choir_leader(%ChoirLeader{} = choir_leader, attrs \\ %{}) do
    ChoirLeader.changeset(choir_leader, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
