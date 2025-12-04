defmodule FlightWeb.FlightsLive.Map do
  use FlightWeb, :live_view

  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex h-screen overflow-hidden absolute inset-0">
      <!-- Left Sidebar -->
      <aside class="w-80 bg-amber-50 border-r-4 border-amber-900 flex flex-col shadow-lg">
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
          <button class="w-full btn btn-primary bg-amber-700 hover:bg-amber-800 border-2 border-amber-900 text-amber-50">
            + Add Destination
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
        <div class="absolute inset-0 flex items-center justify-center text-slate-500">
          Map will go here
        </div>
      </main>
    </div>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end
end
