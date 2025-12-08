defmodule Flight.Flights.Data do
  alias Flight.Repo

  def seed_airports do
    file = Path.join([:code.priv_dir(:flight), "data", "airports.dat"])

    file
    |> File.stream!()
    |> Stream.map(&String.trim/1)
    |> Stream.reject(&(&1 == ""))
    |> Stream.map(fn line ->
      [
        id,
        name,
        _city,
        _country,
        iata,
        icao,
        lat,
        lng,
        _alt,
        _tz_offset,
        _dst,
        _ts_db,
        _type,
        _src
      ] =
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
end
