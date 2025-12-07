defmodule FlightWeb.FlightsLive.Map do
  use FlightWeb, :live_view

  @impl true
  def render(assigns) do
    ~H"""
    <div class="grid grid-cols-[300px_1fr] h-screen overflow-hidden inset-0">
      <!-- Left Sidebar -->
      <aside class="bg-amber-50 border-r-4 border-amber-900 flex flex-col shadow-lg">
        <!-- Logo/Brand - Passport Stamp Style -->
        <div class="p-6 border-b-2 border-amber-800">
          <div class="w-32 h-32 mx-auto rounded-full border-4 border-amber-900 flex items-center justify-center bg-amber-100 shadow-inner transform -rotate-3">
            <div class="text-center transform rotate-3">
              <div class="text-2xl font-bold text-amber-900">PIN</div>
              <div class="text-xs text-amber-800">✈</div>
              <div class="text-2xl font-bold text-amber-900">FLIGHTS</div>
            </div>
          </div>
        </div>
        
    <!-- Controls Section -->
        <div class="flex-1 overflow-y-auto p-6 space-y-4">
          <!-- Add Pin Button -->
          <button
            class={"w-full btn btn-primary border-2 text-amber-50 #{if @mode == :pin, do: "bg-amber-900 hover:bg-amber-950 border-amber-950 animate-pulse", else: "bg-amber-700 hover:bg-amber-800 border-amber-900"}"}
            phx-click="toggle_mode"
          >
            <%= if @mode == :pin do %>
              📍 Click Map to Pin (or click to cancel)
            <% else %>
              + Add Destination
            <% end %>
          </button>
          
    <!-- View Deals Button with Badge -->
          <button class="w-full btn btn-secondary bg-red-800 hover:bg-red-900 border-2 border-red-950 text-amber-50 relative">
            View Deals
            <!-- Badge - only shows when there are deals -->
            <!-- <span class="absolute -top-2 -right-2 bg-red-600 text-white text-xs font-bold rounded-full w-6 h-6 flex items-center justify-center border-2 border-white">3</span> -->
          </button>
          
    <!-- Placeholder for future pins list -->
          <div class="mt-8 text-amber-800 text-sm italic">
            Drop pins on destinations you'd like to visit
          </div>
        </div>
        
    <!-- User Menu Footer -->
        <div class="p-4 border-t-2 border-amber-800 bg-amber-100">
          <div class="text-xs text-amber-900 mb-2">user@example.com</div>
          <div class="flex gap-2 text-xs">
            <.link href={~p"/users/settings"} class="text-amber-800 hover:text-amber-950 underline">
              Settings
            </.link>
            <.link
              href={~p"/users/log-out"}
              method="delete"
              class="text-amber-800 hover:text-amber-950 underline"
            >
              Log out
            </.link>
          </div>
        </div>
      </aside>
      
    <!-- Main Content Area (Map will go here) -->
      <main class="flex-1 relative bg-slate-100">
        <div class={"h-full transition-all #{if @mode == :pin, do: "ring-8 ring-inset ring-amber-500/50 shadow-inner", else: ""}"}>
          <div
            id="map"
            phx-hook="FlightMap"
            phx-update="ignore"
            data-pin-mode={@mode == :pin}
            class="h-full"
          >
          </div>
        </div>
      </main>
    </div>

    <!-- Flash messages - positioned absolutely to avoid map interference -->
    <div class="fixed top-4 right-4 z-[9999]">
      <Layouts.flash_group flash={@flash} />
    </div>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    pins = Flight.Flights.list_pins(socket.assigns.current_scope.user)

    socket =
      socket
      |> assign(mode: :idle, pins: pins)
      |> push_event("load_pins", %{pins: serialize_pins(pins)})

    {:ok, socket}
  end

  @impl true
  def handle_event("toggle_mode", _params, socket) do
    mode = next_mode(socket.assigns.mode)
    {:noreply, assign(socket, :mode, mode)}
  end

  @impl true
  def handle_event("add_pin", %{"lat" => lat, "lng" => lng}, socket) do
    socket =
      case Flight.Flights.create_pin(socket.assigns.current_scope.user, %{lat: lat, lng: lng}) do
        {:ok, pin} ->
          socket
          |> put_flash(:info, "Pin added")
          |> assign(:pins, [pin | socket.assigns.pins])
          |> push_event("pin_added", %{pin: serialize_pin(pin)})

        {:error, _changeset} ->
          put_flash(socket, :error, "Unable to add pin")
      end
      |> assign(:mode, :idle)

    {:noreply, socket}
  end

  defp next_mode(:idle), do: :pin
  defp next_mode(:pin), do: :idle

  defp serialize_pins(pins), do: Enum.map(pins, &serialize_pin/1)

  defp serialize_pin(pin) do
    %{
      id: pin.id,
      lat: pin.lat,
      lng: pin.lng
    }
  end
end
