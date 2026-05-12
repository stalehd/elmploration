const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");

const host = process.env.HOST || "127.0.0.1";
const port = Number(process.env.PORT || 3000);
const rootDir = __dirname;

const contentTypes = new Map([
  [".css", "text/css; charset=utf-8"],
  [".elm", "text/plain; charset=utf-8"],
  [".gif", "image/gif"],
  [".html", "text/html; charset=utf-8"],
  [".jpeg", "image/jpeg"],
  [".jpg", "image/jpeg"],
  [".js", "text/javascript; charset=utf-8"],
  [".json", "application/json; charset=utf-8"],
  [".mvt", "application/vnd.mapbox-vector-tile"],
  [".png", "image/png"],
  [".svg", "image/svg+xml"],
  [".txt", "text/plain; charset=utf-8"],
  [".webp", "image/webp"]
]);

function safePath(urlPathname) {
  const decoded = decodeURIComponent(urlPathname);
  const targetPath = decoded === "/" ? "/index.html" : decoded;
  const normalized = path.normalize(targetPath).replace(/^(\.\.[/\\])+/, "");
  return path.join(rootDir, normalized);
}

function send(response, statusCode, headers, body) {
  response.writeHead(statusCode, headers);
  response.end(body);
}

const server = http.createServer((request, response) => {
  const requestUrl = new URL(request.url, `http://${request.headers.host}`);
  const filePath = safePath(requestUrl.pathname);

  if (!filePath.startsWith(rootDir)) {
    send(response, 403, { "content-type": "text/plain; charset=utf-8" }, "Forbidden");
    return;
  }

  fs.stat(filePath, (statError, stats) => {
    if (statError || !stats.isFile()) {
      send(response, 404, { "content-type": "text/plain; charset=utf-8" }, "Not found");
      return;
    }

    const ext = path.extname(filePath).toLowerCase();
    const contentType = contentTypes.get(ext) || "application/octet-stream";

    response.writeHead(200, {
      "content-type": contentType,
      "cache-control": ext === ".png" || ext === ".mvt" ? "public, max-age=3600" : "no-cache"
    });

    fs.createReadStream(filePath).pipe(response);
  });
});

server.listen(port, host, () => {
  console.log(`Elm MapLibre demo available at http://${host}:${port}`);
});
