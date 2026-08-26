defmodule NacApp.OrchestraMemberService do
  @moduledoc """
  The OrchestraMemberService context.
  """

  alias NacApp.LogsService
  alias NacApp.Apostlearea
  alias NacApp.ApostledistrictService
  alias NacApp.OrchestraInstrumentService
  alias NacApp.OrchestraMemberService.OrchestraMember
  alias NacApp.RandomNumber
  alias NacApp.Repo
  import Ecto.Query, warn: false

  def list_orchestra_members do
    Repo.all(OrchestraMember)
  end

  def list_visible_orchestra_members do
    OrchestraMember
    |> where([member], member.status not in ["DEL", "deleted", "Deleted"])
    |> Repo.all()
  end

  def instrument_counts_by_location("region") do
    [%{id: "region", name: "Region", count: count_visible_orchestra_members()}]
  end

  def instrument_counts_by_location("area") do
    counts =
      OrchestraMember
      |> visible_orchestra_members_query()
      |> where([member], not is_nil(member.area_id))
      |> group_by([member], member.area_id)
      |> order_by([member], desc: count(member.id), asc: member.area_id)
      |> select([member], %{id: member.area_id, count: count(member.id)})
      |> Repo.all()

    area_names =
      counts
      |> Enum.map(& &1.id)
      |> Apostlearea.apostlearea_name_map()

    put_location_names(counts, area_names, "Area")
  end

  def instrument_counts_by_location("district") do
    counts =
      OrchestraMember
      |> visible_orchestra_members_query()
      |> where([member], not is_nil(member.district_id))
      |> group_by([member], member.district_id)
      |> order_by([member], desc: count(member.id), asc: member.district_id)
      |> select([member], %{id: member.district_id, count: count(member.id)})
      |> Repo.all()

    district_names =
      counts
      |> Enum.map(& &1.id)
      |> ApostledistrictService.apostledistrict_name_map()

    put_location_names(counts, district_names, "District")
  end

  def instrument_counts_by_location(_level), do: instrument_counts_by_location("area")

  def count_visible_orchestra_members do
    OrchestraMember
    |> visible_orchestra_members_query()
    |> Repo.aggregate(:count, :id)
  end

  def get_visible_orchestra_member_by_man_number(man_number) do
    normalized_man_number = man_number |> to_string() |> String.trim()

    OrchestraMember
    |> where(
      [member],
      member.man_number == ^normalized_man_number and
        member.status not in ["DEL", "deleted", "Deleted"]
    )
    |> Repo.one()
  end

  def get_orchestra_member!(id), do: Repo.get!(OrchestraMember, id)

  def create_orchestra_member(attrs) do
    attrs = put_generated_man_number(attrs)

    %OrchestraMember{}
    |> OrchestraMember.changeset(attrs)
    |> validate_instrument_available()
    |> Repo.insert()
    |> sync_instrument_assignment()
    |> log_result("create_orchestra_member", attrs)
  end

  def update_orchestra_member(%OrchestraMember{} = orchestra_member, attrs) do
    attrs = ignore_man_number(attrs)

    orchestra_member
    |> OrchestraMember.changeset(attrs)
    |> validate_instrument_available()
    |> Repo.update()
    |> sync_instrument_assignment()
    |> log_result("update_orchestra_member", attrs)
  end

  def activate_orchestra_member(id, user_id) do
    id
    |> get_orchestra_member!()
    |> update_orchestra_member(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_orchestra_member(id, user_id) do
    id
    |> get_orchestra_member!()
    |> update_orchestra_member(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_orchestra_member(id, user_id) do
    id
    |> get_orchestra_member!()
    |> update_orchestra_member(%{"status" => "DEL", "updated_by" => user_id})
  end

  def mark_instrument_returned(instrument, user_id) do
    instrument_name = instrument.instrument_name
    instrument_label = instrument_label(instrument)

    OrchestraMember
    |> Repo.all()
    |> Enum.reject(&(&1.status == "DEL"))
    |> Enum.filter(&assigned_to_instrument?(&1, instrument_name, instrument_label))
    |> Enum.each(fn orchestra_member ->
      orchestra_member
      |> OrchestraMember.changeset(%{"assigned_to" => "Returned", "updated_by" => user_id})
      |> Repo.update()
      |> log_result("mark_instrument_returned", %{
        instrument_name: instrument_name,
        instrument_label: instrument_label,
        updated_by: user_id
      })
    end)

    :ok
  end

  def change_orchestra_member(%OrchestraMember{} = orchestra_member, attrs \\ %{}) do
    OrchestraMember.changeset(orchestra_member, attrs)
  end

  defp visible_orchestra_members_query(query) do
    query
    |> where([member], member.status not in ["DEL", "deleted", "Deleted"])
  end

  defp put_location_names(counts, names, fallback_prefix) do
    Enum.map(counts, fn count ->
      Map.put(count, :name, Map.get(names, count.id, "#{fallback_prefix} #{count.id}"))
    end)
  end

  defp put_generated_man_number(attrs) do
    attrs
    |> ignore_man_number()
    |> put_man_number(RandomNumber.next(OrchestraMember, :man_number))
  end

  defp ignore_man_number(attrs) do
    attrs
    |> Map.delete(:man_number)
    |> Map.delete("man_number")
  end

  defp put_man_number(attrs, man_number) do
    if Enum.all?(Map.keys(attrs), &is_binary/1) do
      Map.put(attrs, "man_number", man_number)
    else
      Map.put(attrs, :man_number, man_number)
    end
  end

  defp sync_instrument_assignment({:ok, %OrchestraMember{} = orchestra_member} = result) do
    OrchestraInstrumentService.assign_instrument_to_member(
      orchestra_member.assigned_to || orchestra_member.instrument_name,
      orchestra_member.man_number,
      orchestra_member.updated_by || orchestra_member.created_by
    )

    result
  end

  defp sync_instrument_assignment(result), do: result

  defp validate_instrument_available(changeset) do
    assigned_to = Ecto.Changeset.get_field(changeset, :assigned_to)
    man_number = Ecto.Changeset.get_field(changeset, :man_number)

    if OrchestraInstrumentService.instrument_available_for_member?(assigned_to, man_number) do
      changeset
    else
      Ecto.Changeset.add_error(
        changeset,
        :assigned_to,
        "is already assigned to another orchestra member"
      )
    end
  end

  defp assigned_to_instrument?(orchestra_member, instrument_name, instrument_label) do
    assigned_to = normalize(orchestra_member.assigned_to)
    member_instrument_name = normalize(orchestra_member.instrument_name)
    normalized_instrument_name = normalize(instrument_name)
    normalized_instrument_label = normalize(instrument_label)

    assigned_to in [normalized_instrument_name, normalized_instrument_label] or
      member_instrument_name in [normalized_instrument_name, normalized_instrument_label]
  end

  defp instrument_label(instrument) do
    [instrument.instrument_name, instrument.asset_tag]
    |> Enum.reject(&(to_string(&1) |> String.trim() == ""))
    |> Enum.join(" - ")
  end

  defp normalize(value), do: value |> to_string() |> String.trim() |> String.downcase()

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
