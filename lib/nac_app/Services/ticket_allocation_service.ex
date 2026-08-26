defmodule NacApp.TicketAllocationService do
  @moduledoc """
  The TicketAllocationService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.AttendanceRegisterService
  alias NacApp.CongrgationRegisterService
  alias NacApp.LogsService
  alias NacApp.TicketAllocationService.TicketAllocation

  @doc """
  Returns the list of ticketallocation.

  ## Examples

      iex> list_ticketallocation()
      [%TicketAllocation{}, ...]

  """
  def list_ticketallocation do
    Repo.all(TicketAllocation)
  end

  def list_printable_ticket_allocations(filter \\ "all", program_event_id \\ nil) do
    TicketAllocation
    |> where([t], t.status != "DEL")
    |> order_by([t], asc: t.id)
    |> Repo.all()
    |> filter_printable_ticket_allocations(filter, normalize_id(program_event_id))
  end

  def print_filter_options do
    [
      {"Select option", ""},
      # {"Attendance rate at least 20%", "attendance_20"},
      # {"Attendance rate at least 30%", "attendance_30"},
      # {"Attendance rate at least 50%", "attendance_50"},
      # {"Attendance rate at least 75%", "attendance_75"},
      # {"Attendance rate at 100%", "attendance_100"},
      {"Only region choir members", "region"},
      {"Only apostle area choir members", "area"},
      {"Only district choir members", "district"},
      {"Only congregation choir members", "congregation"}
    ]
  end

  def print_filter_label(filter) do
    print_filter_options()
    |> Enum.find_value("All printable ticket allocations", fn {label, value} ->
      if value == normalize_print_filter(filter), do: label
    end)
  end

  @doc """
  Gets a single ticket_allocation.

  Raises `Ecto.NoResultsError` if the Ticket allocation does not exist.

  ## Examples

      iex> get_ticket_allocation!(123)
      %TicketAllocation{}

      iex> get_ticket_allocation!(456)
      ** (Ecto.NoResultsError)

  """
  def get_ticket_allocation!(id), do: Repo.get!(TicketAllocation, id)

  @doc """
  Creates a ticket_allocation.

  ## Examples

      iex> create_ticket_allocation(%{field: value})
      {:ok, %TicketAllocation{}}

      iex> create_ticket_allocation(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_ticket_allocation(attrs) do
    %TicketAllocation{}
    |> TicketAllocation.changeset(ensure_receipt_number(attrs))
    |> Repo.insert()
    |> log_result("create_ticket_allocation", attrs)
  end

  @doc """
  Updates a ticket_allocation.

  ## Examples

      iex> update_ticket_allocation(ticket_allocation, %{field: new_value})
      {:ok, %TicketAllocation{}}

      iex> update_ticket_allocation(ticket_allocation, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_ticket_allocation(%TicketAllocation{} = ticket_allocation, attrs) do
    ticket_allocation
    |> TicketAllocation.changeset(attrs)
    |> Repo.update()
    |> log_result("update_ticket_allocation", attrs)
  end

  def activate_ticket_allocation(id, user_id) do
    id
    |> get_ticket_allocation!()
    |> update_ticket_allocation(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_ticket_allocation(id, user_id) do
    id
    |> get_ticket_allocation!()
    |> update_ticket_allocation(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_ticket_allocation(id, user_id) do
    id
    |> get_ticket_allocation!()
    |> update_ticket_allocation(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a ticket_allocation.

  ## Examples

      iex> delete_ticket_allocation(ticket_allocation)
      {:ok, %TicketAllocation{}}

      iex> delete_ticket_allocation(ticket_allocation)
      {:error, %Ecto.Changeset{}}

  """
  def delete_ticket_allocation(%TicketAllocation{} = ticket_allocation) do
    Repo.delete(ticket_allocation)
    |> log_result("delete_ticket_allocation", ticket_allocation)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking ticket_allocation changes.

  ## Examples

      iex> change_ticket_allocation(ticket_allocation)
      %Ecto.Changeset{data: %TicketAllocation{}}

  """
  def change_ticket_allocation(%TicketAllocation{} = ticket_allocation, attrs \\ %{}) do
    TicketAllocation.changeset(ticket_allocation, attrs)
  end

  def next_receipt_number do
    TicketAllocation
    |> select([t], t.receipt_number)
    |> Repo.all()
    |> Enum.map(&receipt_sequence/1)
    |> Enum.max(fn -> 0 end)
    |> Kernel.+(1)
    |> Integer.to_string()
    |> String.pad_leading(9, "0")
  end

  defp ensure_receipt_number(attrs) when is_map(attrs) do
    cond do
      receipt_present?(Map.get(attrs, "receipt_number")) ->
        attrs

      receipt_present?(Map.get(attrs, :receipt_number)) ->
        attrs

      Enum.any?(Map.keys(attrs), &is_binary/1) ->
        Map.put(attrs, "receipt_number", next_receipt_number())

      true ->
        Map.put(attrs, :receipt_number, next_receipt_number())
    end
  end

  defp receipt_present?(value), do: value |> to_string() |> String.trim() != ""

  defp receipt_sequence(nil), do: 0

  defp receipt_sequence(receipt_number) do
    receipt_number
    |> to_string()
    |> String.split("-")
    |> List.first()
    |> to_string()
    |> Integer.parse()
    |> case do
      {number, _rest} -> number
      :error -> 0
    end
  end

  defp filter_printable_ticket_allocations(ticket_allocations, filter, program_event_id) do
    case normalize_print_filter(filter) do
      "all" ->
        if program_event_id do
          printable_tickets_from_register_scope(
            ticket_allocations,
            present_members_for_program_event(program_event_id)
          )
        else
          ticket_allocations
        end

      "attendance_" <> threshold ->
        filter_by_attendance_rate(
          ticket_allocations,
          parse_threshold(threshold),
          program_event_id
        )

      "region" ->
        printable_tickets_from_register_scope(
          ticket_allocations,
          CongrgationRegisterService.list_region_choir_registers()
          |> filter_present_members_for_program_event(program_event_id)
        )

      "area" ->
        printable_tickets_from_register_scope(
          ticket_allocations,
          CongrgationRegisterService.list_area_choir_registers()
          |> filter_present_members_for_program_event(program_event_id)
        )

      "district" ->
        printable_tickets_from_register_scope(
          ticket_allocations,
          CongrgationRegisterService.list_district_choir_registers()
          |> filter_present_members_for_program_event(program_event_id)
        )

      "congregation" ->
        printable_tickets_from_register_scope(
          ticket_allocations,
          CongrgationRegisterService.list_congregation_choir_registers()
          |> filter_present_members_for_program_event(program_event_id)
        )

      _filter ->
        ticket_allocations
    end
  end

  defp filter_by_attendance_rate(ticket_allocations, threshold, program_event_id) do
    visible_members =
      CongrgationRegisterService.list_visible_congrgationregisters()

    members_by_id = Map.new(visible_members, &{&1.id, &1})

    attendance_by_member =
      AttendanceRegisterService.list_visible_attendance_registers()
      |> filter_attendance_by_program_event(program_event_id)
      |> Enum.group_by(& &1.congrgation_register_id)

    qualifying_members =
      attendance_by_member
      |> Enum.filter(fn {_member_id, records} -> attendance_rate(records) >= threshold end)
      |> Enum.map(fn {member_id, _records} -> Map.get(members_by_id, member_id) end)
      |> Enum.reject(&is_nil/1)

    printable_tickets_from_members(ticket_allocations, qualifying_members)
  end

  defp present_members_for_program_event(nil), do: []

  defp present_members_for_program_event(program_event_id) do
    present_member_ids =
      AttendanceRegisterService.list_visible_attendance_registers()
      |> filter_attendance_by_program_event(program_event_id)
      |> Enum.filter(&(&1.attendance_status == "present"))
      |> Enum.map(& &1.congrgation_register_id)
      |> MapSet.new()

    CongrgationRegisterService.list_visible_congrgationregisters()
    |> Enum.filter(&MapSet.member?(present_member_ids, &1.id))
  end

  defp filter_present_members_for_program_event(members, nil), do: members

  defp filter_present_members_for_program_event(members, program_event_id) do
    present_member_ids =
      AttendanceRegisterService.list_visible_attendance_registers()
      |> filter_attendance_by_program_event(program_event_id)
      |> Enum.filter(&(&1.attendance_status == "present"))
      |> Enum.map(& &1.congrgation_register_id)
      |> MapSet.new()

    Enum.filter(members, &MapSet.member?(present_member_ids, &1.id))
  end

  defp filter_attendance_by_program_event(attendance, nil), do: attendance

  defp filter_attendance_by_program_event(attendance, program_event_id) do
    Enum.filter(attendance, &(&1.program_event_id == program_event_id))
  end

  defp printable_tickets_from_register_scope(ticket_allocations, registers) do
    printable_tickets_from_members(ticket_allocations, registers)
  end

  defp printable_tickets_from_members(ticket_allocations, members) do
    tickets_by_name = Map.new(ticket_allocations, fn ticket -> {person_key(ticket), ticket} end)

    Enum.map(members, fn member ->
      Map.get(tickets_by_name, person_key(member), printable_ticket_from_member(member))
    end)
  end

  defp printable_ticket_from_member(member) do
    %{
      id: "member-#{member.id}",
      class_id: nil,
      receipt_number: member.member_number || "M#{member.id}",
      first_name: member.first_name,
      last_name: member.last_name,
      created_by: member.created_by,
      updated_by: member.updated_by,
      status: member.status,
      inserted_at: member.inserted_at,
      updated_at: member.updated_at
    }
  end

  defp attendance_rate(records) do
    total = length(records)

    if total == 0 do
      0.0
    else
      present = Enum.count(records, &(&1.attendance_status == "present"))
      present / total * 100
    end
  end

  defp person_key(person) do
    [Map.get(person, :first_name), Map.get(person, :last_name)]
    |> Enum.map(&normalize_key/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
  end

  defp parse_threshold(value) do
    case Integer.parse(value) do
      {threshold, ""} -> threshold
      _ -> 0
    end
  end

  defp normalize_id(nil), do: nil
  defp normalize_id(""), do: nil
  defp normalize_id(value) when is_integer(value), do: value

  defp normalize_id(value) do
    case Integer.parse(to_string(value)) do
      {id, ""} -> id
      _invalid -> nil
    end
  end

  defp normalize_print_filter(filter) do
    filter
    |> to_string()
    |> String.trim()
    |> case do
      "" -> "all"
      value -> value
    end
  end

  defp normalize_key(value) do
    value
    |> to_string()
    |> String.downcase()
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
