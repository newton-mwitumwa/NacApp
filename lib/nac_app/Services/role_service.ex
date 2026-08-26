defmodule NacApp.RoleService do
  @moduledoc """
  The RoleService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.RoleService.Role

  @new_managed_tables ~w(program_event orchestra_member orchestra_instrument rehearsal_plan)

  @new_managed_permissions for table <- @new_managed_tables,
                               action <- ~w(create update view delete),
                               do: "#{action}_#{table}"

  @doc """
  Returns the list of roles.

  ## Examples

      iex> list_roles()
      [%Role{}, ...]

  """
  def list_roles do
    Role
    |> Repo.all()
    |> Enum.map(&with_new_permissions/1)
  end

  def list_active_roles do
    Role
    |> where([r], r.status in ["A", "active", "Active"])
    |> order_by([r], asc: r.role_name)
    |> Repo.all()
    |> Enum.map(&with_new_permissions/1)
  end

  def role_name_map(ids) do
    ids =
      ids
      |> List.wrap()
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()

    Role
    |> where([r], r.id in ^ids)
    |> select([r], {r.id, r.role_name})
    |> Repo.all()
    |> Map.new()
  end

  @doc """
  Gets a single role.

  Raises `Ecto.NoResultsError` if the Role does not exist.

  ## Examples

      iex> get_role!(123)
      %Role{}

      iex> get_role!(456)
      ** (Ecto.NoResultsError)

  """
  def get_role!(id), do: Role |> Repo.get!(id) |> with_new_permissions()

  def get_role(nil), do: nil

  def get_role(id) when is_binary(id) do
    case Integer.parse(id) do
      {id, ""} -> get_role(id)
      _ -> nil
    end
  end

  def get_role(id), do: Role |> Repo.get(id) |> with_new_permissions()

  @doc """
  Creates a role.

  ## Examples

      iex> create_role(%{field: value})
      {:ok, %Role{}}

      iex> create_role(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_role(attrs) do
    %Role{}
    |> Role.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_role", attrs)
  end

  @doc """
  Updates a role.

  ## Examples

      iex> update_role(role, %{field: new_value})
      {:ok, %Role{}}

      iex> update_role(role, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_role(%Role{} = role, attrs) do
    role
    |> Role.changeset(attrs)
    |> Repo.update()
    |> log_result("update_role", attrs)
  end

  def activate_role(id, user_id) do
    id
    |> get_role!()
    |> update_role(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_role(id, user_id) do
    id
    |> get_role!()
    |> update_role(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_role(id, user_id) do
    id
    |> get_role!()
    |> update_role(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a role.

  ## Examples

      iex> delete_role(role)
      {:ok, %Role{}}

      iex> delete_role(role)
      {:error, %Ecto.Changeset{}}

  """
  def delete_role(%Role{} = role) do
    Repo.delete(role)
    |> log_result("delete_role", role)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking role changes.

  ## Examples

      iex> change_role(role)
      %Ecto.Changeset{data: %Role{}}

  """
  def change_role(%Role{} = role, attrs \\ %{}) do
    Role.changeset(role, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result

  defp with_new_permissions(nil), do: nil

  defp with_new_permissions(%Role{} = role) do
    if legacy_system_admin?(role) do
      rights =
        Enum.reduce(@new_managed_permissions, role.rights || %{}, &Map.put_new(&2, &1, "true"))

      %{role | rights: rights}
    else
      role
    end
  end

  defp legacy_system_admin?(role) do
    role.role_name
    |> to_string()
    |> String.trim()
    |> String.downcase()
    |> Kernel.in(["administrator", "admin"])
  end
end
