# Elm SPA Bootstrap

This project is a small Elm single-page application with:

- two pages, each in its own module with its own `Model`, `Msg`, `update`, and `view`
- a lightweight development server with Elm's debugger enabled
- automatic live reload in development after successful rebuilds
- separate API base URLs for development and production
- support for splitting styles across multiple CSS source files
- a release build that outputs only `index.html`, `elm.js`, and `styles.css`

## Commands

### Start the development server

```bash
npm run dev
```

This serves the app at [http://localhost:3000](http://localhost:3000) and rebuilds automatically when files in `src/` or `scripts/` change.

The build scripts keep a project-local Elm cache in `.elm-home/`, so building does not depend on writing to your global `~/.elm` directory.

Development builds pass this API URL into Elm:

```text
http://localhost:8000/api
```

### Create a release build

```bash
npm run build
```

The build output is written to `dist/`:

- `dist/index.html`
- `dist/elm.js`
- `dist/styles.css`

Production builds pass this API URL into Elm:

```text
/api
```

Production builds also minify `elm.js` with `uglifyjs`.

## Project structure

```text
src/
  Main.elm
  Route.elm
  Pages/
    Home.elm
    Reports.elm
  styles/
    base.css
    layout.css
    components.css
scripts/
  build.mjs
  dev-server.mjs
```

All `.css` files in `src/styles/` are merged in filename order into the emitted `styles.css`.
