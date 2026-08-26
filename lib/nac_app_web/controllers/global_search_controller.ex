defmodule NacAppWeb.GlobalSearchController do
  use NacAppWeb, :controller

  alias NacApp.GlobalSearch

  def index(conn, %{"q" => query}) do
    json(conn, %{results: GlobalSearch.search(conn.assigns.current_user, query)})
  end

  def index(conn, _params) do
    json(conn, %{results: []})
  end
end
