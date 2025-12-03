defmodule FlightWeb.PageController do
  use FlightWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
