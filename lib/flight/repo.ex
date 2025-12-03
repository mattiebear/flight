defmodule Flight.Repo do
  use Ecto.Repo,
    otp_app: :flight,
    adapter: Ecto.Adapters.Postgres
end
