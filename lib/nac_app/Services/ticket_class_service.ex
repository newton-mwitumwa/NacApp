defmodule NacApp.TicketClassService do
  @moduledoc """
  The TicketClassService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.TicketClassService.TicketClass

  @doc """
  Returns the list of ticketclasses.

  ## Examples

      iex> list_ticketclasses()
      [%TicketClass{}, ...]

  """
  def list_ticketclasses do
    Repo.all(TicketClass)
  end

  @doc """
  Gets a single ticket_class.

  Raises `Ecto.NoResultsError` if the Ticket class does not exist.

  ## Examples

      iex> get_ticket_class!(123)
      %TicketClass{}

      iex> get_ticket_class!(456)
      ** (Ecto.NoResultsError)

  """
  def get_ticket_class!(id), do: Repo.get!(TicketClass, id)

  @doc """
  Creates a ticket_class.

  ## Examples

      iex> create_ticket_class(%{field: value})
      {:ok, %TicketClass{}}

      iex> create_ticket_class(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_ticket_class(attrs) do
    %TicketClass{}
    |> TicketClass.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_ticket_class", attrs)
  end

  @doc """
  Updates a ticket_class.

  ## Examples

      iex> update_ticket_class(ticket_class, %{field: new_value})
      {:ok, %TicketClass{}}

      iex> update_ticket_class(ticket_class, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_ticket_class(%TicketClass{} = ticket_class, attrs) do
    ticket_class
    |> TicketClass.changeset(attrs)
    |> Repo.update()
    |> log_result("update_ticket_class", attrs)
  end

  def activate_ticket_class(id, user_id) do
    id
    |> get_ticket_class!()
    |> update_ticket_class(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_ticket_class(id, user_id) do
    id
    |> get_ticket_class!()
    |> update_ticket_class(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_ticket_class(id, user_id) do
    id
    |> get_ticket_class!()
    |> update_ticket_class(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a ticket_class.

  ## Examples

      iex> delete_ticket_class(ticket_class)
      {:ok, %TicketClass{}}

      iex> delete_ticket_class(ticket_class)
      {:error, %Ecto.Changeset{}}

  """
  def delete_ticket_class(%TicketClass{} = ticket_class) do
    Repo.delete(ticket_class)
    |> log_result("delete_ticket_class", ticket_class)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking ticket_class changes.

  ## Examples

      iex> change_ticket_class(ticket_class)
      %Ecto.Changeset{data: %TicketClass{}}

  """
  def change_ticket_class(%TicketClass{} = ticket_class, attrs \\ %{}) do
    TicketClass.changeset(ticket_class, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
