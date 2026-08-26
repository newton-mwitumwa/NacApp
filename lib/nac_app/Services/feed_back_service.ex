defmodule NacApp.FeedBackService do
  @moduledoc """
  The FeedBackService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.FeedBackService.FeedBack

  @doc """
  Returns the list of feedback.

  ## Examples

      iex> list_feedback()
      [%FeedBack{}, ...]

  """
  def list_feedback do
    FeedBack
    |> order_by([f], desc: f.inserted_at)
    |> Repo.all()
  end

  @doc """
  Gets a single feed_back.

  Raises `Ecto.NoResultsError` if the Feed back does not exist.

  ## Examples

      iex> get_feed_back!(123)
      %FeedBack{}

      iex> get_feed_back!(456)
      ** (Ecto.NoResultsError)

  """
  def get_feed_back!(id), do: Repo.get!(FeedBack, id)

  @doc """
  Creates a feed_back.

  ## Examples

      iex> create_feed_back(%{field: value})
      {:ok, %FeedBack{}}

      iex> create_feed_back(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_feed_back(attrs) do
    %FeedBack{}
    |> FeedBack.changeset(attrs)
    |> Repo.insert()
    |> LogsService.record_result("create_feedback", attrs)
  end

  @doc """
  Creates feedback from the public landing page contact form.
  """
  def create_contact_feedback(attrs) do
    attrs =
      attrs
      |> Map.take(["name", "email", "message", "spam_answer", "consent"])
      |> then(fn attrs ->
        %{
          reporter_name: attrs["name"],
          reporter_email: attrs["email"],
          message: attrs["message"],
          protection_value: attrs["spam_answer"],
          isagree: truthy?(attrs["consent"]),
          status: "A",
          created_by: 0,
          updated_by: 0
        }
      end)

    create_feed_back(attrs)
  end

  @doc """
  Updates a feed_back.

  ## Examples

      iex> update_feed_back(feed_back, %{field: new_value})
      {:ok, %FeedBack{}}

      iex> update_feed_back(feed_back, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_feed_back(%FeedBack{} = feed_back, attrs) do
    feed_back
    |> FeedBack.changeset(attrs)
    |> Repo.update()
    |> LogsService.record_result("update_feedback", attrs)
  end

  @doc """
  Deletes a feed_back.

  ## Examples

      iex> delete_feed_back(feed_back)
      {:ok, %FeedBack{}}

      iex> delete_feed_back(feed_back)
      {:error, %Ecto.Changeset{}}

  """
  def delete_feed_back(%FeedBack{} = feed_back) do
    feed_back
    |> Repo.delete()
    |> LogsService.record_result("delete_feedback", feed_back)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking feed_back changes.

  ## Examples

      iex> change_feed_back(feed_back)
      %Ecto.Changeset{data: %FeedBack{}}

  """
  def change_feed_back(%FeedBack{} = feed_back, attrs \\ %{}) do
    FeedBack.changeset(feed_back, attrs)
  end

  defp truthy?(value) when value in [true, "true", "on", "1", 1], do: true
  defp truthy?(_value), do: false
end
