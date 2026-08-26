defmodule NacApp.Repo do
  use Ecto.Repo,
    otp_app: :nac_app,
    # adapter: Ecto.Adapters.Postgres
    adapter: Ecto.Adapters.Tds
end
