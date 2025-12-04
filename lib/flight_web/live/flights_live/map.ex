defmodule FlightWeb.FlightsLive.Map do
  use FlightWeb, :live_view

  @impl true
  def render(assigns) do
    ~H"""
    <h1>Flights live</h1>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end
end
