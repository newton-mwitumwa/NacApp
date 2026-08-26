defmodule NacAppWeb.PdfMusicLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.PdfMusicService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Pdf music {@pdf_music.id}
        <:subtitle>This is a pdf_music record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/pdfmusics"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/pdfmusics/#{@pdf_music}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit pdf_music
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Province">{@pdf_music.province}</:item>
        <:item title="Pdf music copy">{@pdf_music.pdf_music_copy}</:item>
        <:item title="Hymn title">{@pdf_music.hymn_title}</:item>
        <:item title="Referral reason">{@pdf_music.rejection_reason}</:item>
        <:item title="Created by">{@pdf_music.created_by}</:item>
        <:item title="Updated by">{@pdf_music.updated_by}</:item>
        <:item title="Status">{@pdf_music.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Pdf music")
     |> assign(:pdf_music, PdfMusicService.get_pdf_music!(id))}
  end
end
