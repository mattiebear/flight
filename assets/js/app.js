// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html";
// Establish Phoenix Socket and LiveView configuration.
import { Socket } from "phoenix";
import { LiveSocket } from "phoenix_live_view";
import { hooks as colocatedHooks } from "phoenix-colocated/flight";
import topbar from "../vendor/topbar";

let Hooks = {};

Hooks.FlightMap = {
  mounted() {
    this.map = L.map("map", {
      // TODO: Start on user's home town and zoomed out
      center: [44.9778, -93.265],
      zoom: 13,
    });

    // Store markers so we can manage them
    this.markers = {};

    this.map.on("click", (e) => {
      const isPinMode = "pinMode" in this.el.dataset;

      if (isPinMode) {
        this.pushEvent("add_pin", e.latlng);
      }
    });

    // TODO: Proxy to hide API key or something. Not worried about it now
    L.tileLayer(
      "https://tile.thunderforest.com/neighbourhood/{z}/{x}/{y}.png?apikey=ceea59263aa147bba4fa272ac52f0be1",
      {
        attribution:
          'Maps &copy; <a href="https://www.thunderforest.com/">Thunderforest</a>, Data &copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
        maxZoom: 19,
      },
    ).addTo(this.map);

    // Listen for initial pins from server
    this.handleEvent("load_pins", ({ pins }) => {
      pins.forEach((pin) => {
        this.addMarker(pin);
      });
    });

    // Listen for new pin added
    this.handleEvent("pin_added", ({ pin }) => {
      this.addMarker(pin);
    });

    // Listen for pin removed
    this.handleEvent("pin_removed", ({ id }) => {
      this.removeMarker(id);
    });
  },

  addMarker(pin) {
    if (this.markers[pin.id]) return; // Already exists

    const marker = L.marker([pin.lat, pin.lng]).addTo(this.map);

    // Optional: add popup with location name
    if (pin.location_name) {
      marker.bindPopup(pin.location_name);
    }

    this.markers[pin.id] = marker;
  },

  removeMarker(id) {
    const marker = this.markers[id];
    if (marker) {
      this.map.removeLayer(marker);
      delete this.markers[id];
    }
  },
};

const csrfToken = document
  .querySelector("meta[name='csrf-token']")
  .getAttribute("content");
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: { _csrf_token: csrfToken },
  hooks: { ...colocatedHooks, ...Hooks },
});

// Show progress bar on live navigation and form submits
topbar.config({ barColors: { 0: "#29d" }, shadowColor: "rgba(0, 0, 0, .3)" });
window.addEventListener("phx:page-loading-start", (_info) => topbar.show(300));
window.addEventListener("phx:page-loading-stop", (_info) => topbar.hide());

// connect if there are any LiveViews on the page
liveSocket.connect();

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket;

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener(
    "phx:live_reload:attached",
    ({ detail: reloader }) => {
      // Enable server log streaming to client.
      // Disable with reloader.disableServerLogs()
      reloader.enableServerLogs();

      // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
      //
      //   * click with "c" key pressed to open at caller location
      //   * click with "d" key pressed to open at function component definition location
      let keyDown;
      window.addEventListener("keydown", (e) => (keyDown = e.key));
      window.addEventListener("keyup", (_e) => (keyDown = null));
      window.addEventListener(
        "click",
        (e) => {
          if (keyDown === "c") {
            e.preventDefault();
            e.stopImmediatePropagation();
            reloader.openEditorAtCaller(e.target);
          } else if (keyDown === "d") {
            e.preventDefault();
            e.stopImmediatePropagation();
            reloader.openEditorAtDef(e.target);
          }
        },
        true,
      );

      window.liveReloader = reloader;
    },
  );
}
