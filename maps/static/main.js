const app = Elm.Main.init();

const fallbackCenter = [10.7522, 59.9139];
const fallbackZoom = 11;

const rasterStyle = {
  version: 8,
  sources: {
    "local-tiles": {
      type: "raster",
      tiles: ["/map/tiles/{z}/{x}/{y}.png"],
      tileSize: 256,
      attribution:
        'Sample tiles from <a href="https://github.com/lab5e/osm-sample-tiles" target="_blank" rel="noreferrer">lab5e/osm-sample-tiles</a>'
    }
  },
  layers: [
    {
      id: "local-tiles",
      type: "raster",
      source: "local-tiles",
      minzoom: 0,
      maxzoom: 22
    }
  ]
};

function mountMap() {
  const mapNode = document.getElementById("map");

  if (!mapNode) {
    window.requestAnimationFrame(mountMap);
    return;
  }

  const map = new maplibregl.Map({
    container: mapNode,
    style: rasterStyle,
    center: fallbackCenter,
    zoom: fallbackZoom
  });

  map.addControl(new maplibregl.NavigationControl(), "top-right");
  map.addControl(new maplibregl.ScaleControl({ unit: "metric" }), "bottom-left");

  map.on("error", (event) => {
    if (event?.error?.status !== 404) {
      console.error("MapLibre error", event.error ?? event);
    }
  });

  map.once("load", () => {
    map.resize();
  });
}

mountMap();
