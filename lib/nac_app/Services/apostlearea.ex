defmodule NacApp.Apostlearea do
  @moduledoc """
  The Apostlearea context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.Apostlearea.Apostleareas
  alias NacApp.ApostledistrictService.ApostleDistrict
  alias NacApp.ApostleSubdistrictService.ApostleSubDistrict
  alias NacApp.AttendanceRegisterService.AttendanceRegister
  alias NacApp.CongregationService.Congregation
  alias NacApp.CongrgationRegisterService.CongrgationRegister

  @doc """
  Returns the list of apostlearea.

  ## Examples

      iex> list_apostlearea()
      [%Apostleareas{}, ...]

  """
  def list_apostlearea do
    Repo.all(Apostleareas)
  end

  def list_active_apostlearea do
    Apostleareas
    |> where([a], a.status in ["A", "active", "Active"])
    |> order_by([a], asc: a.apostlearea_name)
    |> Repo.all()
  end

  # NacApp.Apostlearea.list_choir_register_apostlearea()
  def list_choir_register_apostlearea do
    Apostleareas
    |> join(:inner, [a], d in ApostleDistrict, on: d.apostlearea_id == a.id)
    |> join(:inner, [_a, d], sd in ApostleSubDistrict, on: sd.district_id == d.id)
    |> join(:inner, [_a, _d, sd], c in Congregation, on: c.subdistrict_id == sd.id)
    |> join(:inner, [_a, _d, _sd, c], r in CongrgationRegister, on: r.congregation_id == c.id)
    |> where(
      [a, _d, _sd, _c, r],
      a.status not in ["DEL", "deleted", "Deleted"] and
        r.status not in ["DEL", "deleted", "Deleted"]
    )
    # |> distinct([a], a.id)
    |> order_by([a], asc: a.apostlearea_name)
    |> Repo.all()
  end

  def choir_member_counts_by_apostle_area do
    Apostleareas
    |> join(:inner, [a], d in ApostleDistrict, on: d.apostlearea_id == a.id)
    |> join(:inner, [_a, d], sd in ApostleSubDistrict, on: sd.district_id == d.id)
    |> join(:inner, [_a, _d, sd], c in Congregation, on: c.subdistrict_id == sd.id)
    |> join(:inner, [_a, _d, _sd, c], r in CongrgationRegister, on: r.congregation_id == c.id)
    |> where(
      [a, _d, _sd, _c, r],
      a.status not in ["DEL", "deleted", "Deleted"] and
        r.status not in ["DEL", "deleted", "Deleted"]
    )
    |> group_by([a], [a.id, a.apostlearea_name])
    |> order_by([a, _d, _sd, _c, r], desc: count(r.id), asc: a.apostlearea_name)
    |> select([a, _d, _sd, _c, r], %{
      id: a.id,
      name: a.apostlearea_name,
      count: count(r.id)
    })
    |> Repo.all()
  end

  def choir_attendance_rates_by_apostle_area do
    Apostleareas
    |> join(:inner, [a], d in ApostleDistrict, on: d.apostlearea_id == a.id)
    |> join(:inner, [_a, d], sd in ApostleSubDistrict, on: sd.district_id == d.id)
    |> join(:inner, [_a, _d, sd], c in Congregation, on: c.subdistrict_id == sd.id)
    |> join(:inner, [_a, _d, _sd, c], r in CongrgationRegister, on: r.congregation_id == c.id)
    |> join(:left, [_a, _d, _sd, _c, r], attendance in AttendanceRegister,
      on:
        attendance.congrgation_register_id == r.id and
          attendance.status not in ["DEL", "deleted", "Deleted"]
    )
    |> where(
      [a, _d, _sd, _c, r, _attendance],
      a.status not in ["DEL", "deleted", "Deleted"] and
        r.status not in ["DEL", "deleted", "Deleted"]
    )
    |> select([a, _d, _sd, _c, _r, attendance], %{
      id: a.id,
      name: a.apostlearea_name,
      attendance_status: attendance.attendance_status
    })
    |> Repo.all()
    |> Enum.group_by(&{&1.id, &1.name})
    |> Enum.map(fn {{id, name}, records} ->
      total = Enum.count(records, &(!is_nil(&1.attendance_status)))
      present = Enum.count(records, &(&1.attendance_status == "present"))
      rate = if total == 0, do: 0, else: round(present / total * 100)

      %{
        id: id,
        name: name,
        present: present,
        total: total,
        rate: rate
      }
    end)
    |> Enum.sort_by(& &1.name)
  end

  def apostlearea_name_map(ids) do
    ids =
      ids
      |> List.wrap()
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()

    Apostleareas
    |> where([a], a.id in ^ids)
    |> select([a], {a.id, a.apostlearea_name})
    |> Repo.all()
    |> Map.new()
  end

  @doc """
  Gets a single apostleareas.

  Raises `Ecto.NoResultsError` if the Apostleareas does not exist.

  ## Examples

      iex> get_apostleareas!(123)
      %Apostleareas{}

      iex> get_apostleareas!(456)
      ** (Ecto.NoResultsError)

  """
  def get_apostleareas!(id), do: Repo.get!(Apostleareas, id)

  @doc """
  Creates a apostleareas.

  ## Examples

      iex> create_apostleareas(%{field: value})
      {:ok, %Apostleareas{}}

      iex> create_apostleareas(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_apostleareas(attrs) do
    %Apostleareas{}
    |> Apostleareas.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_apostleareas", attrs)
  end

  @doc """
  Updates a apostleareas.

  ## Examples

      iex> update_apostleareas(apostleareas, %{field: new_value})
      {:ok, %Apostleareas{}}

      iex> update_apostleareas(apostleareas, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_apostleareas(%Apostleareas{} = apostleareas, attrs) do
    apostleareas
    |> Apostleareas.changeset(attrs)
    |> Repo.update()
    |> log_result("update_apostleareas", attrs)
  end

  def activate_apostleareas(id, user_id) do
    id
    |> get_apostleareas!()
    |> update_apostleareas(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_apostleareas(id, user_id) do
    id
    |> get_apostleareas!()
    |> update_apostleareas(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_apostleareas(id, user_id) do
    id
    |> get_apostleareas!()
    |> update_apostleareas(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a apostleareas.

  ## Examples

      iex> delete_apostleareas(apostleareas)
      {:ok, %Apostleareas{}}

      iex> delete_apostleareas(apostleareas)
      {:error, %Ecto.Changeset{}}

  """
  def delete_apostleareas(%Apostleareas{} = apostleareas) do
    Repo.delete(apostleareas)
    |> log_result("delete_apostleareas", apostleareas)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking apostleareas changes.

  ## Examples

      iex> change_apostleareas(apostleareas)
      %Ecto.Changeset{data: %Apostleareas{}}

  """
  def change_apostleareas(%Apostleareas{} = apostleareas, attrs \\ %{}) do
    Apostleareas.changeset(apostleareas, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
