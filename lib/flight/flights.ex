defmodule Flight.Flights do
  import Ecto.Query

  alias Ecto.Changeset
  alias Flight.Flights.Pin
  alias Flight.Repo

  def create_pin(user, attrs) do
    %Pin{}
    |> Pin.changeset(attrs)
    |> Changeset.put_change(:user_id, user.id)
    |> Repo.insert()
  end

  def list_pins(user) do
    query = from p in Pin, where: p.user_id == ^user.id
    Repo.all(query)
  end
end
