defmodule Flight.Flights do
  import Ecto.Query

  alias Ecto.Changeset
  alias Flight.Flights.Pin
  alias Flight.Repo

  def seed_airports do
    file = Path.join([:code.priv_dir(:flight), "data", "airports.dat"])

    file
    |> File.stream!()
    |> Stream.map(&String.trim/1)
    |> Stream.reject(&(&1 == ""))
    |> Stream.map(fn line ->
      [id, name, city, country, iata, icao, lat, lng, alt, tz_offset, dst, ts_db, type, src] =
        line
        |> String.split(~r/,(?=(?:[^"]*"[^"]*")*[^"]*$)/)
        |> Enum.map(&String.trim(&1, "\""))
        |> Enum.map(fn
          "\\N" -> nil
          val -> val
        end)

      now = DateTime.utc_now() |> DateTime.truncate(:second)
      {external_id, _rest} = Integer.parse(id)
      {lat, _bin} = Float.parse(lat)
      {lng, _bin} = Float.parse(lng)

      %{
        external_id: external_id,
        name: name,
        iata_code: iata,
        icao_code: icao,
        lat: lat,
        lng: lng,
        inserted_at: now,
        updated_at: now
      }
    end)
    |> Stream.chunk_every(500)
    |> Enum.each(fn batch ->
      Repo.insert_all(Flight.Flights.Airport, batch)
    end)
  end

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
