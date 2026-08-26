defmodule NacApp.AudioMusicService do
  @moduledoc """
  The AudioMusicService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.AudioClassGroupService.AudioClassGroup
  alias NacApp.AudioMusicService.AudioMusic

  @doc """
  Returns the list of audio_musics.

  ## Examples

      iex> list_audio_musics()
      [%AudioMusic{}, ...]

  """
  def list_audio_musics do
    AudioMusic
    |> order_by([a], desc: a.inserted_at)
    |> Repo.all()
  end

  def list_landing_audio_musics do
    AudioMusic
    |> join(:inner, [a], g in AudioClassGroup, on: g.id == a.category_type_id)
    |> where([a, g], a.status == "A" and g.status == "A")
    |> order_by([a, _g], desc: a.inserted_at)
    |> select([a, g], %{
      id: a.id,
      category_name: g.category_type,
      pdf_file: a.pdf_file,
      audio_file: a.audio_file
    })
    |> Repo.all()
  end

  @doc """
  Gets a single audio_music.

  Raises `Ecto.NoResultsError` if the audio music record does not exist.

  ## Examples

      iex> get_audio_music!(123)
      %AudioMusic{}

      iex> get_audio_music!(456)
      ** (Ecto.NoResultsError)

  """
  def get_audio_music!(id), do: Repo.get!(AudioMusic, id)

  @doc """
  Creates a audio_music.

  ## Examples

      iex> create_audio_music(%{field: value})
      {:ok, %AudioMusic{}}

      iex> create_audio_music(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_audio_music(attrs) do
    %AudioMusic{}
    |> AudioMusic.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_audio_music", attrs)
  end

  @doc """
  Updates a audio_music.

  ## Examples

      iex> update_audio_music(audio_music, %{field: new_value})
      {:ok, %AudioMusic{}}

      iex> update_audio_music(audio_music, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_audio_music(%AudioMusic{} = audio_music, attrs) do
    audio_music
    |> AudioMusic.changeset(attrs)
    |> Repo.update()
    |> log_result("update_audio_music", attrs)
  end

  def activate_audio_music(id, user_id) do
    id
    |> get_audio_music!()
    |> update_audio_music(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_audio_music(id, user_id) do
    id
    |> get_audio_music!()
    |> update_audio_music(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_audio_music(id, user_id) do
    id
    |> get_audio_music!()
    |> update_audio_music(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a audio_music.

  ## Examples

      iex> delete_audio_music(audio_music)
      {:ok, %AudioMusic{}}

      iex> delete_audio_music(audio_music)
      {:error, %Ecto.Changeset{}}

  """
  def delete_audio_music(%AudioMusic{} = audio_music) do
    Repo.delete(audio_music)
    |> log_result("delete_audio_music", audio_music)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking audio_music changes.

  ## Examples

      iex> change_audio_music(audio_music)
      %Ecto.Changeset{data: %AudioMusic{}}

  """
  def change_audio_music(%AudioMusic{} = audio_music, attrs \\ %{}) do
    AudioMusic.changeset(audio_music, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
