defmodule NacApp.ChurchRegisterService do
  @moduledoc """
  The ChurchRegisterService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.ChurchRegisterService.ChurchRegister
  alias NacApp.CongrgationRegisterService.CongrgationRegister
  alias NacApp.MemberNumber

  @doc """
  Returns the list of churchregisters.

  ## Examples

      iex> list_churchregisters()
      [%ChurchRegister{}, ...]

  """
  def list_churchregisters do
    Repo.all(ChurchRegister)
  end

  def count_visible_churchregisters do
    ChurchRegister
    |> where([register], register.status not in ["DEL", "deleted", "Deleted"])
    |> Repo.aggregate(:count, :id)
  end

  @doc """
  Gets a single church_register.

  Raises `Ecto.NoResultsError` if the Church register does not exist.

  ## Examples

      iex> get_church_register!(123)
      %ChurchRegister{}

      iex> get_church_register!(456)
      ** (Ecto.NoResultsError)

  """
  def get_church_register!(id), do: Repo.get!(ChurchRegister, id)

  @doc """
  Creates a church_register.

  ## Examples

      iex> create_church_register(%{field: value})
      {:ok, %ChurchRegister{}}

      iex> create_church_register(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_church_register(attrs) do
    %ChurchRegister{}
    |> ChurchRegister.changeset(put_generated_member_number(attrs))
    |> Repo.insert()
    |> log_result("create_church_register", attrs)
  end

  @doc """
  Updates a church_register.

  ## Examples

      iex> update_church_register(church_register, %{field: new_value})
      {:ok, %ChurchRegister{}}

      iex> update_church_register(church_register, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_church_register(%ChurchRegister{} = church_register, attrs) do
    church_register
    |> ChurchRegister.changeset(ignore_member_number(attrs))
    |> Repo.update()
    |> log_result("update_church_register", attrs)
  end

  def activate_church_register(id, user_id) do
    id
    |> get_church_register!()
    |> update_church_register(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_church_register(id, user_id) do
    id
    |> get_church_register!()
    |> update_church_register(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_church_register(id, user_id) do
    id
    |> get_church_register!()
    |> update_church_register(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a church_register.

  ## Examples

      iex> delete_church_register(church_register)
      {:ok, %ChurchRegister{}}

      iex> delete_church_register(church_register)
      {:error, %Ecto.Changeset{}}

  """
  def delete_church_register(%ChurchRegister{} = church_register) do
    Repo.delete(church_register)
    |> log_result("delete_church_register", church_register)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking church_register changes.

  ## Examples

      iex> change_church_register(church_register)
      %Ecto.Changeset{data: %ChurchRegister{}}

  """
  def change_church_register(%ChurchRegister{} = church_register, attrs \\ %{}) do
    ChurchRegister.changeset(church_register, attrs)
  end

  defp put_generated_member_number(attrs) do
    attrs
    |> ignore_member_number()
    |> put_member_number(MemberNumber.next([ChurchRegister, CongrgationRegister]))
  end

  defp ignore_member_number(attrs) do
    attrs
    |> Map.delete(:member_number)
    |> Map.delete("member_number")
  end

  defp put_member_number(attrs, member_number) do
    if Enum.all?(Map.keys(attrs), &is_binary/1) do
      Map.put(attrs, "member_number", member_number)
    else
      Map.put(attrs, :member_number, member_number)
    end
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
