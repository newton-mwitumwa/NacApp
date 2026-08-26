defmodule NacApp.ThemeService do
  @moduledoc """
  The ThemeService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.ThemeService.Theme

  @doc """
  Returns the list of themes.

  ## Examples

      iex> list_themes()
      [%Theme{}, ...]

  """
  def list_themes do
    Repo.all(Theme)
  end

  def latest_active_theme do
    Theme
    |> where([theme], theme.status == "A")
    |> order_by([theme], desc: theme.inserted_at)
    |> limit(1)
    |> Repo.one()
  end

  @doc """
  Gets a single theme.

  Raises `Ecto.NoResultsError` if the Theme does not exist.

  ## Examples

      iex> get_theme!(123)
      %Theme{}

      iex> get_theme!(456)
      ** (Ecto.NoResultsError)

  """
  def get_theme!(id), do: Repo.get!(Theme, id)

  @doc """
  Creates a theme.

  ## Examples

      iex> create_theme(%{field: value})
      {:ok, %Theme{}}

      iex> create_theme(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_theme(attrs) do
    %Theme{}
    |> Theme.changeset(attrs)
    |> Repo.insert()
    |> LogsService.record_result("create_theme", attrs)
  end

  @doc """
  Updates a theme.

  ## Examples

      iex> update_theme(theme, %{field: new_value})
      {:ok, %Theme{}}

      iex> update_theme(theme, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_theme(%Theme{} = theme, attrs) do
    theme
    |> Theme.changeset(attrs)
    |> Repo.update()
    |> LogsService.record_result("update_theme", attrs)
  end

  def activate_theme(id, user_id) do
    id
    |> get_theme!()
    |> update_theme(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_theme(id, user_id) do
    id
    |> get_theme!()
    |> update_theme(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_theme(id, user_id) do
    id
    |> get_theme!()
    |> update_theme(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a theme.

  ## Examples

      iex> delete_theme(theme)
      {:ok, %Theme{}}

      iex> delete_theme(theme)
      {:error, %Ecto.Changeset{}}

  """
  def delete_theme(%Theme{} = theme) do
    theme
    |> Repo.delete()
    |> LogsService.record_result("delete_theme", theme)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking theme changes.

  ## Examples

      iex> change_theme(theme)
      %Ecto.Changeset{data: %Theme{}}

  """
  def change_theme(%Theme{} = theme, attrs \\ %{}) do
    Theme.changeset(theme, attrs)
  end
end
