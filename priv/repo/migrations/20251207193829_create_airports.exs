defmodule Flight.Repo.Migrations.CreateAirports do
  use Ecto.Migration

  def change do
    create table(:airports) do
      add :external_id, :integer, null: false
      add :lat, :float, null: false
      add :lng, :float, null: false
      add :name, :string, null: false
      add :iata_code, :string
      add :icao_code, :string

      timestamps(type: :utc_datetime)
    end

    create index(:airports, [:external_id])
    create index(:airports, [:lat])
    create index(:airports, [:lng])
  end
end
