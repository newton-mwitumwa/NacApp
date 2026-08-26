defmodule NacApp.AnnouncementsService do
  @moduledoc """
  The AnnouncementsService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.AnnouncementsService.Announcement

  @doc """
  Returns the list of announcements.

  ## Examples

      iex> list_announcements()
      [%Announcement{}, ...]

  """
  def list_announcements do
    Repo.all(Announcement)
  end

  def list_active_announcements(limit \\ 3) do
    Announcement
    |> where([announcement], announcement.status == "A")
    |> order_by([announcement], desc: announcement.date_and_time, desc: announcement.inserted_at)
    |> limit(^limit)
    |> Repo.all()
  end

  @doc """
  Gets a single announcement.

  Raises `Ecto.NoResultsError` if the Announcement does not exist.

  ## Examples

      iex> get_announcement!(123)
      %Announcement{}

      iex> get_announcement!(456)
      ** (Ecto.NoResultsError)

  """
  def get_announcement!(id), do: Repo.get!(Announcement, id)

  @doc """
  Creates a announcement.

  ## Examples

      iex> create_announcement(%{field: value})
      {:ok, %Announcement{}}

      iex> create_announcement(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_announcement(attrs) do
    %Announcement{}
    |> Announcement.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_announcement", attrs)
  end

  @doc """
  Updates a announcement.

  ## Examples

      iex> update_announcement(announcement, %{field: new_value})
      {:ok, %Announcement{}}

      iex> update_announcement(announcement, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_announcement(%Announcement{} = announcement, attrs) do
    announcement
    |> Announcement.changeset(attrs)
    |> Repo.update()
    |> log_result("update_announcement", attrs)
  end

  def activate_announcement(id, user_id) do
    id
    |> get_announcement!()
    |> update_announcement(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_announcement(id, user_id) do
    id
    |> get_announcement!()
    |> update_announcement(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_announcement(id, user_id) do
    id
    |> get_announcement!()
    |> update_announcement(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a announcement.

  ## Examples

      iex> delete_announcement(announcement)
      {:ok, %Announcement{}}

      iex> delete_announcement(announcement)
      {:error, %Ecto.Changeset{}}

  """
  def delete_announcement(%Announcement{} = announcement) do
    Repo.delete(announcement)
    |> log_result("delete_announcement", announcement)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking announcement changes.

  ## Examples

      iex> change_announcement(announcement)
      %Ecto.Changeset{data: %Announcement{}}

  """
  def change_announcement(%Announcement{} = announcement, attrs \\ %{}) do
    Announcement.changeset(announcement, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
