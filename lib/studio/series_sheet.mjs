// Zero-dependency headless Chrome CDP contact-sheet renderer for `bin/series-sheet`.
// Renders each member SVG inside an isolated data-URI <img> so SVG filter/clipPath IDs
// never collide across plates, preserving feTurbulence risograph effects faithfully.
//
// Manifest JSON schema passed via argv[2]:
//   {
//     title: string,
//     slug: string,
//     subtitle: string,
//     outPath: string,
//     columns: number,
//     mixedAspect: boolean,
//     items: [{ plate, index, count, slug, title, dimensions, frameLabel?, svgPath, palette: ["#hex", ...] }, ...]
//   }

import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { pathToFileURL } from "node:url";

import { CDPClient, closeChrome, launchChrome, resolveChrome } from "./cdp.mjs";

function escapeHtml(value) {
  return String(value ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function buildHtml(manifest) {
  const cols = Math.max(1, Math.min(4, Number(manifest.columns) || 2));
  const mixed = Boolean(manifest.mixedAspect);
  const cards = manifest.items
    .map((item) => {
      const svgRaw = fs.readFileSync(item.svgPath);
      const b64 = svgRaw.toString("base64");
      const swatches = (item.palette || [])
        .slice(0, 12)
        .map((hex) => `<span class="swatch" style="background:${escapeHtml(hex)}"></span>`)
        .join("");
      const aspect = item.aspectRatio || "1 / 1";
      const metaRight = [item.dimensions, item.frameLabel].filter(Boolean).join(" · ");
      return `
        <figure class="cell">
          <div class="frame" style="--aspect:${escapeHtml(aspect)}">
            <img src="data:image/svg+xml;base64,${b64}" alt="${escapeHtml(item.title)}">
          </div>
          <figcaption>
            <div class="meta">
              <span class="plate">${escapeHtml(item.index)}/${escapeHtml(item.count)} · FIG. ${escapeHtml(item.plate)}</span>
              <span class="dim">${escapeHtml(metaRight)}</span>
            </div>
            <div class="title">${escapeHtml(item.title)}</div>
            <div class="slug">${escapeHtml(item.slug)}</div>
            ${swatches ? `<div class="swatches">${swatches}</div>` : ""}
          </figcaption>
        </figure>`;
    })
    .join("\n");

  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>${escapeHtml(manifest.title)} Contact Sheet</title>
  <style>
    * { box-sizing: border-box; }
    body {
      margin: 0;
      padding: 32px;
      background: #f7f7f2;
      color: #16181c;
      font-family: ui-monospace, "SFMono-Regular", Menlo, Monaco, Consolas, monospace;
      width: 1400px;
    }
    header {
      display: flex;
      justify-content: space-between;
      align-items: baseline;
      border-bottom: 2px solid #16181c;
      padding-bottom: 12px;
      margin-bottom: 24px;
    }
    h1 {
      margin: 0;
      font-size: 26px;
      letter-spacing: -0.02em;
    }
    .sub {
      color: #505660;
      font-size: 13px;
    }
    .grid {
      display: grid;
      grid-template-columns: repeat(${cols}, minmax(0, 1fr));
      gap: 20px;
      align-items: start;
    }
    .grid--mixed {
      display: flex;
      flex-wrap: wrap;
      justify-content: center;
      align-items: flex-end;
      gap: 22px;
    }
    .cell {
      margin: 0;
      background: #ffffff;
      border: 1.5px solid #16181c;
      padding: 12px;
      display: flex;
      flex-direction: column;
      gap: 10px;
    }
    .grid--mixed .cell {
      flex: 0 1 auto;
    }
    .frame {
      position: relative;
      width: 100%;
      aspect-ratio: var(--aspect, 1 / 1);
      background: #efefea;
      border: 1px solid #c8cbc4;
      overflow: hidden;
    }
    .grid--mixed .frame {
      height: 320px;
      width: auto;
      aspect-ratio: var(--aspect, 1 / 1);
      background: transparent;
      border: 0;
    }
    .frame img {
      display: block;
      width: 100%;
      height: 100%;
      object-fit: contain;
    }
    figcaption {
      display: flex;
      flex-direction: column;
      gap: 4px;
    }
    .meta {
      display: flex;
      justify-content: space-between;
      font-size: 11px;
      color: #505660;
      text-transform: uppercase;
      letter-spacing: 0.05em;
    }
    .title {
      font-size: 15px;
      font-weight: 700;
      color: #16181c;
    }
    .slug {
      font-size: 11px;
      color: #505660;
    }
    .swatches {
      display: flex;
      gap: 3px;
      margin-top: 4px;
    }
    .swatch {
      width: 14px;
      height: 14px;
      border: 1px solid rgba(22, 24, 28, 0.25);
      display: inline-block;
    }
    footer {
      margin-top: 20px;
      padding-top: 10px;
      border-top: 1px dashed #c8cbc4;
      font-size: 11px;
      color: #505660;
      display: flex;
      justify-content: space-between;
    }
  </style>
</head>
<body>
  <header>
    <h1>${escapeHtml(manifest.title)}</h1>
    <span class="sub">${escapeHtml(manifest.subtitle)}</span>
  </header>
  <main class="${mixed ? "grid--mixed" : "grid"}">
    ${cards}
  </main>
  <footer>
    <span>SERIES // ${escapeHtml(manifest.slug)}</span>
    <span>asobi-me contact sheet</span>
  </footer>
</body>
</html>`;
}

async function main() {
  const manifestPath = process.argv[2];
  if (!manifestPath) {
    throw new Error("Usage: node lib/studio/series_sheet.mjs <manifest.json>");
  }
  const dbg = (msg) => {
    if (process.env.SERIES_SHEET_DEBUG) console.error(`[series-sheet] ${msg}`);
  };

  const manifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
  const chromePath = resolveChrome();
  dbg(`chrome=${chromePath}`);
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-series-sheet-"));
  const htmlPath = path.join(tmpDir, "sheet.html");
  fs.writeFileSync(htmlPath, buildHtml(manifest), "utf8");
  dbg(`wrote html bytes=${fs.statSync(htmlPath).size}`);

  let proc;
  let client;
  try {
    // Keep GPU disabled, deviceScaleFactor at 1, and captureBeyondViewport false:
    // on macOS headless Chrome, capturing 4+ large feTurbulence SVGs at 2x with
    // captureBeyondViewport: true hangs inside Page.captureScreenshot indefinitely.
    const launched = await launchChrome(chromePath, tmpDir, { headed: false, disableGpu: true });
    proc = launched.proc;
    client = new CDPClient(launched.wsUrl, { defaultTimeoutMs: 30000 });
    await client.connect();

    const { targetInfos } = await client.send("Target.getTargets");
    let pageTarget = targetInfos.find((t) => t.type === "page");
    if (!pageTarget) {
      const created = await client.send("Target.createTarget", { url: "about:blank" });
      pageTarget = { targetId: created.targetId };
    }
    const { sessionId } = await client.send("Target.attachToTarget", { targetId: pageTarget.targetId, flatten: true });
    await client.send("Page.enable", {}, sessionId);
    await client.send("Runtime.enable", {}, sessionId);
    await client.send(
      "Emulation.setDeviceMetricsOverride",
      { width: 1400, height: 900, deviceScaleFactor: 1, mobile: false },
      sessionId
    );

    await client.send("Page.navigate", { url: pathToFileURL(htmlPath).href }, sessionId);
    await new Promise((r) => setTimeout(r, 800));

    await client.send(
      "Runtime.evaluate",
      {
        expression: `Promise.all(Array.from(document.images).map(img => img.complete ? img.decode().catch(() => {}) : new Promise(res => { img.onload = () => img.decode().catch(() => {}).then(res); img.onerror = res; })))`,
        awaitPromise: true
      },
      sessionId
    );
    await new Promise((r) => setTimeout(r, 200));

    const { result } = await client.send(
      "Runtime.evaluate",
      {
        expression: `({ w: Math.ceil(document.body.getBoundingClientRect().width), h: Math.ceil(document.body.scrollHeight) })`,
        returnByValue: true
      },
      sessionId
    );
    const width = Math.max(1400, result.value.w);
    const height = Math.max(400, result.value.h);
    dbg(`size=${width}x${height}`);

    await client.send(
      "Emulation.setDeviceMetricsOverride",
      { width, height, deviceScaleFactor: 1, mobile: false },
      sessionId
    );
    await new Promise((r) => setTimeout(r, 150));

    const shot = await client.send(
      "Page.captureScreenshot",
      { format: "png", captureBeyondViewport: false },
      sessionId
    );
    dbg(`captured bytes=${shot.data.length}`);

    fs.mkdirSync(path.dirname(manifest.outPath), { recursive: true });
    fs.writeFileSync(manifest.outPath, Buffer.from(shot.data, "base64"));
  } finally {
    closeChrome({ proc, client, userDataDir: tmpDir });
  }
}

main()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error(err);
    process.exit(1);
  });
