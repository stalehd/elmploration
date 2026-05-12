import { copyFile, cp, mkdir, readdir, readFile, writeFile } from "node:fs/promises";
import { spawn } from "node:child_process";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, "..");
const elmHome = path.join(rootDir, ".elm-home");
const cachedElmHome = path.join(os.homedir(), ".elm", "0.19.1");
const mode = process.argv[2] === "production" ? "production" : "development";
const outputDir = mode === "production" ? "dist" : "dev";
const apiBaseUrl = mode === "production" ? "/api" : "http://localhost:8000/api";
const cssSourceDir = path.join(rootDir, "src", "styles");
const elmArgs =
  mode === "production"
    ? [ "make", "src/Main.elm", "--optimize", "--output", `${outputDir}/elm.js` ]
    : [ "make", "src/Main.elm", "--debug", "--output", `${outputDir}/elm.js` ];

function liveReloadScript() {
  return `<script>
      (function () {
        var source = new EventSource("/__live-reload");

        source.addEventListener("reload", function () {
          window.location.reload();
        });

        source.addEventListener("error", function () {
          console.warn("Live reload connection lost. Retrying...");
        });
      }());
    </script>`;
}

function buildHtml(baseUrl) {
  const devScript = mode === "development" ? `\n    ${liveReloadScript()}` : "";

  return `<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Elm Bootstrap</title>
    <link rel="stylesheet" href="/styles.css">
  </head>
  <body>
    <div id="app"></div>
    <script src="/elm.js"></script>
    <script>
      Elm.Main.init({
        node: document.getElementById("app"),
        flags: {
          apiBaseUrl: "${baseUrl}"
        }
      });
    </script>
    ${devScript}
  </body>
</html>
`;
}

function runElmMake(args) {
  return new Promise((resolve, reject) => {
    const child = spawn("elm", args, {
      cwd: rootDir,
      stdio: "inherit",
      env: {
        ...process.env,
        ELM_HOME: elmHome
      }
    });

    child.on("exit", (code) => {
      if (code === 0) {
        resolve();
      } else {
        reject(new Error(`elm ${args.join(" ")} exited with code ${code}`));
      }
    });

    child.on("error", reject);
  });
}

function runUglify(inputFile) {
  return new Promise((resolve, reject) => {
    const child = spawn("uglifyjs", [
      inputFile,
      "--compress",
      "pure_funcs=[F2,F3,F4,F5,F6,F7,F8,F9,A2,A3,A4,A5,A6,A7,A8,A9]",
      "--mangle",
      "--output",
      inputFile
    ], {
      cwd: rootDir,
      stdio: "inherit"
    });

    child.on("exit", (code) => {
      if (code === 0) {
        resolve();
      } else {
        reject(new Error(`uglifyjs exited with code ${code}`));
      }
    });

    child.on("error", reject);
  });
}

async function ensureElmHome() {
  await mkdir(path.join(elmHome, "0.19.1"), { recursive: true });

  await cp(path.join(cachedElmHome, "packages"), path.join(elmHome, "0.19.1", "packages"), {
    recursive: true,
    force: false,
    errorOnExist: false
  });

  await mkdir(path.join(elmHome, "0.19.1", "repl"), { recursive: true });
  await copyFile(
    path.join(cachedElmHome, "packages", "registry.dat"),
    path.join(elmHome, "0.19.1", "packages", "registry.dat")
  );
}

async function bundleCss() {
  const entries = await readdir(cssSourceDir, { withFileTypes: true });
  const cssFiles = entries
    .filter((entry) => entry.isFile() && entry.name.endsWith(".css"))
    .map((entry) => entry.name)
    .sort();

  if (cssFiles.length === 0) {
    throw new Error("No CSS source files found in src/styles/");
  }

  const sections = await Promise.all(
    cssFiles.map(async (fileName) => {
      const content = await readFile(path.join(cssSourceDir, fileName), "utf8");
      return `/* ${fileName} */\n${content.trim()}`;
    })
  );

  return `${sections.join("\n\n")}\n`;
}

await ensureElmHome();
await mkdir(path.join(rootDir, outputDir), { recursive: true });
await runElmMake(elmArgs);
if (mode === "production") {
  await runUglify(path.join(rootDir, outputDir, "elm.js"));
}
await writeFile(path.join(rootDir, outputDir, "styles.css"), await bundleCss(), "utf8");
await writeFile(path.join(rootDir, outputDir, "index.html"), buildHtml(apiBaseUrl), "utf8");

console.log(`Built ${mode} assets in ${outputDir}/`);
