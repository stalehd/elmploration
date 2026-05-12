# Elm MapLibre Demo

This project is a tiny Elm application that renders the page shell and lets MapLibre GL JS mount a map using raster tiles served from `map/tiles`.

## Project layout

- `src/Main.elm`: Elm page shell.
- `static/main.js`: boots Elm and initializes MapLibre.
- `static/app.css`: page and map styling.
- `server.js`: no-dependency static file server for the demo.
- `map/tiles`: expected location for local sample raster tiles.

## Tiles

The demo expects tiles at:

`map/tiles/{z}/{x}/{y}.png`

You mentioned [`lab5e/osm-sample-tiles`](https://github.com/lab5e/osm-sample-tiles). Copy that repository's tile content into `map/tiles`, or clone it elsewhere and copy its `map/tiles` directory into this project.

If you want a helper script, this repo also includes:

```bash
chmod +x scripts/fetch-sample-tiles.sh
./scripts/fetch-sample-tiles.sh
```

## Run

Build the Elm app:

```bash
./build.sh
```

The build script stores `ELM_HOME` inside the project so it works cleanly in sandboxed environments too.

Start the local server:

```bash
node server.js
```

Then open:

`http://127.0.0.1:3000`

## Notes

- The page is Elm-first, but MapLibre is initialized from JavaScript after Elm mounts the map container.
- `index.html` currently loads MapLibre GL JS from `unpkg.com`. If you want a fully offline setup, we can vendor that dependency locally too.
