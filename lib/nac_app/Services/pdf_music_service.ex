defmodule NacApp.PdfMusicService do
  @moduledoc """
  The PdfMusicService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.PdfMusicService.PdfMusic

  @doc """
  Returns the list of pdfmusics.

  ## Examples

      iex> list_pdfmusics()
      [%PdfMusic{}, ...]

  """
  def list_pdfmusics do
    PdfMusic
    |> order_by([p], desc: p.inserted_at)
    |> Repo.all()
  end

  @doc """
  Gets a single pdf_music.

  Raises `Ecto.NoResultsError` if the Pdf music does not exist.

  ## Examples

      iex> get_pdf_music!(123)
      %PdfMusic{}

      iex> get_pdf_music!(456)
      ** (Ecto.NoResultsError)

  """
  def get_pdf_music!(id), do: Repo.get!(PdfMusic, id)

  @doc """
  Creates a pdf_music.

  ## Examples

      iex> create_pdf_music(%{field: value})
      {:ok, %PdfMusic{}}

      iex> create_pdf_music(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_pdf_music(attrs) do
    %PdfMusic{}
    |> PdfMusic.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_pdf_music", attrs)
  end

  @doc """
  Updates a pdf_music.

  ## Examples

      iex> update_pdf_music(pdf_music, %{field: new_value})
      {:ok, %PdfMusic{}}

      iex> update_pdf_music(pdf_music, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_pdf_music(%PdfMusic{} = pdf_music, attrs) do
    pdf_music
    |> PdfMusic.changeset(attrs)
    |> Repo.update()
    |> log_result("update_pdf_music", attrs)
  end

  def approve_pdf_music(id, user_id) do
    id
    |> get_pdf_music!()
    |> update_pdf_music(%{
      "status" => "approved",
      "updated_by" => user_id,
      "rejection_reason" => nil
    })
  end

  def reject_pdf_music(id, user_id, rejection_reason) do
    id
    |> get_pdf_music!()
    |> update_pdf_music(%{
      "status" => "referred",
      "updated_by" => user_id,
      "rejection_reason" => rejection_reason
    })
  end

  @doc """
  Deletes a pdf_music.

  ## Examples

      iex> delete_pdf_music(pdf_music)
      {:ok, %PdfMusic{}}

      iex> delete_pdf_music(pdf_music)
      {:error, %Ecto.Changeset{}}

  """
  def delete_pdf_music(%PdfMusic{} = pdf_music) do
    Repo.delete(pdf_music)
    |> log_result("delete_pdf_music", pdf_music)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking pdf_music changes.

  ## Examples

      iex> change_pdf_music(pdf_music)
      %Ecto.Changeset{data: %PdfMusic{}}

  """
  def change_pdf_music(%PdfMusic{} = pdf_music, attrs \\ %{}) do
    PdfMusic.changeset(pdf_music, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
