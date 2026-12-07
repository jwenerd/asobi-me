// Zero-dependency headless Chrome CDP rasterizer (requires Node >= 22 for global WebSocket; tested on Node v26).
// Swaps SVG frames inside one persistent Chrome page and pipes lossless PNGs to ffmpeg.
//
// Manifest JSON schema passed via argv[2]:
//   {
//     width: number, height: number, fps: number,
//     viewBox: [vx, vy, vw, vh], grainSvg: string,
//     frames: [{ bg: string, svg: string }, ...],
//     outPath: string   // destination lossless intermediate .mkv
//   }

import { spawn } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const DEFAULT_CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";

function resolveChrome() {
  const candidates = [
    process.env.CHROME_BIN,
    DEFAULT_CHROME,
    "/usr/bin/google-chrome",
    "/usr/bin/chromium",
    "/usr/bin/chromium-browser"
  ].filter(Boolean);

  for (const c of candidates) {
    if (fs.existsSync(c)) return c;
  }
  throw new Error("Could not locate Chrome executable. Set CHROME_BIN to override.");
}

// Launches headless Chrome with an ephemeral DevTools port (`0`) and isolated temp profile,
// resolving once Chrome prints its `ws://` DevTools WebSocket endpoint.
async function launchChrome(chromePath, userDataDir) {
  const headed = process.env.CHROME_HEADED === "1";
  const disableGpu = process.platform === "linux" || process.env.CHROME_DISABLE_GPU === "1";
  const args = [
    ...(headed ? [] : ["--headless=new"]),
    "--remote-debugging-port=0",
    ...(disableGpu ? ["--disable-gpu"] : []),
    "--disable-crash-reporter",
    "--disable-background-timer-throttling",
    "--disable-backgrounding-occluded-windows",
    "--disable-renderer-backgrounding",
    "--hide-scrollbars",
    "--no-first-run",
    "--no-default-browser-check",
    `--user-data-dir=${userDataDir}`
  ];
  if (process.env.CHROME_NO_SANDBOX === "1") {
    args.push("--no-sandbox", "--disable-dev-shm-usage");
  }
  args.push("about:blank");

  const proc = spawn(
    chromePath,
    args,
    { stdio: ["ignore", "pipe", "pipe"] }
  );

  const wsUrl = await new Promise((resolve, reject) => {
    let stderr = "";
    const timer = setTimeout(() => {
      reject(new Error(`Timed out waiting for Chrome DevTools URL. stderr:\n${stderr}`));
    }, 15000);

    const onData = (chunk) => {
      const text = chunk.toString("utf8");
      stderr += text;
      const match = stderr.match(/DevTools listening on (ws:\/\/[^\s]+)/);
      if (match) {
        clearTimeout(timer);
        resolve(match[1]);
      }
    };

    proc.stderr.on("data", onData);
    proc.stdout.on("data", onData);
    proc.once("exit", (code) => {
      clearTimeout(timer);
      reject(new Error(`Chrome exited prematurely (${code}). stderr:\n${stderr}`));
    });
  });

  return { proc, wsUrl };
}

class CDPClient {
  constructor(wsUrl) {
    this.ws = new WebSocket(wsUrl);
    this.nextId = 1;
    this.pending = new Map();
  }

  async connect() {
    await new Promise((resolve, reject) => {
      this.ws.addEventListener("open", resolve, { once: true });
      this.ws.addEventListener("error", (err) => reject(new Error(`WebSocket error: ${err.message || err}`)), {
        once: true
      });
    });

    this.ws.addEventListener("message", (event) => {
      const msg = JSON.parse(event.data);
      if (msg.id && this.pending.has(msg.id)) {
        const { resolve, reject } = this.pending.get(msg.id);
        this.pending.delete(msg.id);
        if (msg.error) {
          reject(new Error(`CDP error ${msg.error.code}: ${msg.error.message}`));
        } else {
          resolve(msg.result);
        }
      }
    });

    const rejectAllPending = (reason) => {
      for (const { reject } of this.pending.values()) {
        reject(new Error(reason));
      }
      this.pending.clear();
    };
    this.ws.addEventListener("close", () => rejectAllPending("CDP WebSocket closed unexpectedly"));
    this.ws.addEventListener("error", (err) => rejectAllPending(`CDP WebSocket error: ${err?.message || err}`));
  }

  send(method, params = {}, sessionId = undefined) {
    const id = this.nextId++;
    const payload = { id, method, params };
    if (sessionId) payload.sessionId = sessionId;

    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
      this.ws.send(JSON.stringify(payload));
    });
  }

  close() {
    try {
      this.ws.close();
    } catch {
      // ignore close errors
    }
  }
}

async function run() {
  const manifestPath = process.argv[2];
  if (!manifestPath) {
    throw new Error("Usage: node chrome_rasterizer.mjs <manifest.json>");
  }

  const manifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
  const { width, height, fps, viewBox, grainSvg, frames, outPath } = manifest;

  const chromePath = resolveChrome();
  const userDataDir = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-chrome-"));
  let chromeProc = null;
  let client = null;
  let ffmpegProc = null;

  const cleanup = () => {
    if (client) client.close();
    if (ffmpegProc && ffmpegProc.exitCode === null && !ffmpegProc.killed) {
      try {
        ffmpegProc.kill("SIGKILL");
      } catch {
        // ignore
      }
    }
    if (chromeProc) {
      chromeProc.stdout?.destroy();
      chromeProc.stderr?.destroy();
      chromeProc.unref?.();
      if (!chromeProc.killed) {
        try {
          chromeProc.kill("SIGKILL");
        } catch {
          // ignore
        }
      }
    }
    try {
      fs.rmSync(userDataDir, { recursive: true, force: true });
    } catch {
      // ignore
    }
  };

  process.on("SIGINT", () => {
    cleanup();
    process.exit(130);
  });
  process.on("SIGTERM", () => {
    cleanup();
    process.exit(143);
  });

  try {
    const launched = await launchChrome(chromePath, userDataDir);
    chromeProc = launched.proc;

    client = new CDPClient(launched.wsUrl);
    await client.connect();

    const { targetInfos } = await client.send("Target.getTargets");
    let pageTarget = targetInfos.find((t) => t.type === "page");
    if (!pageTarget) {
      const created = await client.send("Target.createTarget", { url: "about:blank" });
      pageTarget = { targetId: created.targetId };
    }

    const { sessionId } = await client.send("Target.attachToTarget", {
      targetId: pageTarget.targetId,
      flatten: true
    });

    await client.send("Page.enable", {}, sessionId);
    await client.send("Runtime.enable", {}, sessionId);
    await client.send(
      "Emulation.setDeviceMetricsOverride",
      {
        width,
        height,
        deviceScaleFactor: 1,
        mobile: false
      },
      sessionId
    );

    // Mount grain once into `<g id="grain">` above `#layer`, then swap only `#bg` fill and `#layer`
    // per frame. Waiting for two `requestAnimationFrame` ticks ensures SVG layout and compositor
    // paint complete before `Page.captureScreenshot` reads the frame surface.
    const [vx, vy, vw, vh] = viewBox;
    const hostHtml = `<!doctype html>
<html>
<head>
<meta charset="utf-8">
<style>
  html, body { margin: 0; padding: 0; width: ${width}px; height: ${height}px; overflow: hidden; background: #000; }
  svg#stage { display: block; width: ${width}px; height: ${height}px; }
</style>
</head>
<body>
  <svg id="stage" xmlns="http://www.w3.org/2000/svg" viewBox="${vx} ${vy} ${vw} ${vh}"
       width="${width}" height="${height}" stroke-linejoin="round" stroke-linecap="round">
    <rect id="bg" x="${vx}" y="${vy}" width="${vw}" height="${vh}" fill="#000"/>
    <g id="layer"></g>
    <g id="grain"></g>
  </svg>
  <script>
    window.__setGrain = (g) => { document.getElementById("grain").innerHTML = g || ""; };
    window.__setFrame = async (bg, svg) => {
      document.getElementById("bg").setAttribute("fill", bg);
      document.getElementById("layer").innerHTML = svg;
      document.getElementById("stage").getBoundingClientRect();
      if (document.fonts && document.fonts.ready) {
        try { await document.fonts.ready; } catch {}
      }
      return new Promise((resolve) => {
        let done = false;
        const finish = () => {
          if (done) return;
          done = true;
          resolve();
        };
        setTimeout(finish, 50);
        requestAnimationFrame(() => requestAnimationFrame(finish));
      });
    };
  </script>
</body>
</html>`;

    const { frameTree } = await client.send("Page.getFrameTree", {}, sessionId);
    await client.send("Page.setDocumentContent", { frameId: frameTree.frame.id, html: hostHtml }, sessionId);

    await client.send(
      "Runtime.evaluate",
      { expression: `window.__setGrain(${JSON.stringify(grainSvg || "")})`, awaitPromise: false },
      sessionId
    );

    // Encode lossless `yuv444p` intermediate MKV into `.tmp.mkv` first, then atomically rename so
    // an interrupted run never leaves a corrupt file that satisfies VideoRenderer's cache check.
    fs.mkdirSync(path.dirname(outPath), { recursive: true });
    const tmpOutPath = `${outPath}.tmp.mkv`;

    ffmpegProc = spawn(
      "ffmpeg",
      [
        "-y",
        "-loglevel",
        "error",
        "-f",
        "image2pipe",
        "-vcodec",
        "png",
        "-r",
        String(fps),
        "-i",
        "-",
        "-c:v",
        "libx264",
        "-crf",
        "0",
        "-preset",
        "ultrafast",
        "-pix_fmt",
        "yuv444p",
        tmpOutPath
      ],
      { stdio: ["pipe", "inherit", "pipe"] }
    );

    let ffmpegStderr = "";
    ffmpegProc.stderr.on("data", (d) => {
      ffmpegStderr += d.toString("utf8");
    });

    const ffmpegDone = new Promise((resolve, reject) => {
      ffmpegProc.once("exit", (code) => {
        if (code === 0) resolve();
        else reject(new Error(`ffmpeg exited with code ${code}: ${ffmpegStderr}`));
      });
    });

    for (let i = 0; i < frames.length; i++) {
      const f = frames[i];
      await client.send(
        "Runtime.evaluate",
        {
          expression: `window.__setFrame(${JSON.stringify(f.bg)}, ${JSON.stringify(f.svg)})`,
          awaitPromise: true
        },
        sessionId
      );

      const { data } = await client.send(
        "Page.captureScreenshot",
        { format: "png", fromSurface: true },
        sessionId
      );

      // Respect Node stream backpressure if ffmpeg temporarily buffers PNG frames.
      const buf = Buffer.from(data, "base64");
      if (!ffmpegProc.stdin.write(buf)) {
        await new Promise((resolve) => ffmpegProc.stdin.once("drain", resolve));
      }
    }

    ffmpegProc.stdin.end();
    await ffmpegDone;
    fs.renameSync(tmpOutPath, outPath);
  } finally {
    cleanup();
  }
}

run()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error(err.stack || err.message || String(err));
    process.exit(1);
  });
