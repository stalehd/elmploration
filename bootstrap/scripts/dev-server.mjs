import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import { spawn } from "node:child_process";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { watch } from "node:fs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, "..");
const host = "127.0.0.1";
const port = 3000;
const liveReloadClients = new Set();

let isBuilding = false;
let queuedBuild = false;

function runBuild() {
  if (isBuilding) {
    queuedBuild = true;
    return Promise.resolve();
  }

  isBuilding = true;

  return new Promise((resolve, reject) => {
    const child = spawn("node", [ "scripts/build.mjs", "development" ], {
      cwd: rootDir,
      stdio: "inherit"
    });

    child.on("exit", (code) => {
      isBuilding = false;

      const shouldRunAgain = queuedBuild;

      if (queuedBuild) {
        queuedBuild = false;
        void runBuild();
      }

      if (code === 0) {
        if (!shouldRunAgain) {
          broadcastReload();
        }
        resolve();
      } else {
        reject(new Error(`development build exited with code ${code}`));
      }
    });

    child.on("error", (error) => {
      isBuilding = false;
      reject(error);
    });
  });
}

function broadcastReload() {
  for (const response of liveReloadClients) {
    response.write("event: reload\n");
    response.write(`data: ${Date.now()}\n\n`);
  }
}

async function serveFile(requestPath) {
  const normalized = requestPath === "/" ? "/index.html" : requestPath;
  const safePath = normalized.endsWith(".js") || normalized.endsWith(".css") || normalized.endsWith(".html")
    ? normalized
    : "/index.html";

  const filePath = path.join(rootDir, "dev", safePath);
  return readFile(filePath);
}

function contentType(requestPath) {
  if (requestPath.endsWith(".js")) {
    return "text/javascript; charset=utf-8";
  }

  if (requestPath.endsWith(".css")) {
    return "text/css; charset=utf-8";
  }

  return "text/html; charset=utf-8";
}

await runBuild();

watch(path.join(rootDir, "src"), { recursive: true }, () => {
  void runBuild().catch((error) => {
    console.error(error.message);
  });
});

watch(path.join(rootDir, "scripts"), { recursive: true }, () => {
  void runBuild().catch((error) => {
    console.error(error.message);
  });
});

const server = createServer(async (request, response) => {
  try {
    const requestPath = request.url ?? "/";

    if (requestPath === "/__live-reload") {
      response.writeHead(200, {
        "content-type": "text/event-stream; charset=utf-8",
        "cache-control": "no-cache, no-transform",
        connection: "keep-alive"
      });
      response.write("retry: 1000\n\n");
      liveReloadClients.add(response);

      request.on("close", () => {
        liveReloadClients.delete(response);
      });

      return;
    }

    const body = await serveFile(requestPath);

    response.writeHead(200, {
      "content-type": contentType(requestPath)
    });
    response.end(body);
  } catch (error) {
    response.writeHead(500, {
      "content-type": "text/plain; charset=utf-8"
    });
    response.end(`Build output is unavailable.\n${String(error)}`);
  }
});

server.listen(port, host, () => {
  console.log(`Development server running at http://${host}:${port}`);
});
