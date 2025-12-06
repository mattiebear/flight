defmodule Flight.Flights.Pin do
  use Ecto.Schema
  import Ecto.Changeset

  schema "pins" do
    field :lat, :float
    field :lng, :float
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(pin, attrs) do
    pin
    |> cast(attrs, [:lat, :lng])
    |> validate_required([:lat, :lng])
    |> validate_number(:lat, greater_than_or_equal_to: -90, less_than_or_equal_to: 90)
    |> validate_number(:lng, greater_than_or_equal_to: -180, less_than_or_equal_to: 180)
  end
end
