defmodule Flight.Flights.Airport do
  use Ecto.Schema

  schema "airports" do
    field :external_id, :integer
    field :lat, :float
    field :lng, :float
    field :name, :string
    field :iata_code, :string
    field :icao_code, :string

    timestamps(type: :utc_datetime)
  end
end
