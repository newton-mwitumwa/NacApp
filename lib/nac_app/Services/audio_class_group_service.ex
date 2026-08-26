defmodule NacApp.AudioClassGroupService do
  @moduledoc """
  The AudioClassGroupService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.AudioClassGroupService.AudioClassGroup

  @doc """
  Returns the list of audio_class_groups.

  ## Examples

      iex> list_audio_class_groups()
      [%AudioClassGroup{}, ...]

  """
  def list_audio_class_groups do
    Repo.all(AudioClassGroup)
  end

  @doc """
  Gets a single audio_class_group.

  Raises `Ecto.NoResultsError` if the Audio class group does not exist.

  ## Examples

      iex> get_audio_class_group!(123)
      %AudioClassGroup{}

      iex> get_audio_class_group!(456)
      ** (Ecto.NoResultsError)

  """
  def get_audio_class_group!(id), do: Repo.get!(AudioClassGroup, id)

  @doc """
  Creates a audio_class_group.

  ## Examples

      iex> create_audio_class_group(%{field: value})
      {:ok, %AudioClassGroup{}}

      iex> create_audio_class_group(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_audio_class_group(attrs) do
    %AudioClassGroup{}
    |> AudioClassGroup.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_audio_class_group", attrs)
  end

  @doc """
  Updates a audio_class_group.

  ## Examples

      iex> update_audio_class_group(audio_class_group, %{field: new_value})
      {:ok, %AudioClassGroup{}}

      iex> update_audio_class_group(audio_class_group, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_audio_class_group(%AudioClassGroup{} = audio_class_group, attrs) do
    audio_class_group
    |> AudioClassGroup.changeset(attrs)
    |> Repo.update()
    |> log_result("update_audio_class_group", attrs)
  end

  def activate_audio_class_group(id, user_id) do
    id
    |> get_audio_class_group!()
    |> update_audio_class_group(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_audio_class_group(id, user_id) do
    id
    |> get_audio_class_group!()
    |> update_audio_class_group(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_audio_class_group(id, user_id) do
    id
    |> get_audio_class_group!()
    |> update_audio_class_group(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a audio_class_group.

  ## Examples

      iex> delete_audio_class_group(audio_class_group)
      {:ok, %AudioClassGroup{}}

      iex> delete_audio_class_group(audio_class_group)
      {:error, %Ecto.Changeset{}}

  """
  def delete_audio_class_group(%AudioClassGroup{} = audio_class_group) do
    Repo.delete(audio_class_group)
    |> log_result("delete_audio_class_group", audio_class_group)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking audio_class_group changes.

  ## Examples

      iex> change_audio_class_group(audio_class_group)
      %Ecto.Changeset{data: %AudioClassGroup{}}

  """
  def change_audio_class_group(%AudioClassGroup{} = audio_class_group, attrs \\ %{}) do
    AudioClassGroup.changeset(audio_class_group, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
