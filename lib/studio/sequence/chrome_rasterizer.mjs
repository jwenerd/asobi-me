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
import { pathToFileURL } from "node:url";

const DEFAULT_CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
const MIN_FRAMES_PER_WORKER = 8;
const MAX_DEFAULT_WORKERS = 6;

/**
 * Resolves how many parallel Chrome workers to launch for a rasterization job.
 *
 * @param {number} frameCount
 * @param {{
 *   env?: Record<string, string | undefined>,
 *   manifestWorkers?: number | string,
 *   availableCpus?: number
 * }} [options]
 * @returns {number}
 */
export function resolveWorkerCount(
  frameCount,
  {
    env = process.env,
    manifestWorkers = undefined,
    availableCpus = os.availableParallelism?.() ?? os.cpus().length
  } = {}
) {
  if (!Number.isFinite(frameCount) || frameCount <= 0) return 1;

  const rawOverride = manifestWorkers ?? env?.RASTERIZER_WORKERS;
  const parsedOverride =
    rawOverride !== undefined && rawOverride !== null && String(rawOverride).trim() !== ""
      ? Number.parseInt(String(rawOverride), 10)
      : Number.NaN;

  const cpuCount = Math.max(1, Number.isFinite(availableCpus) ? availableCpus : 1);
  const desired =
    Number.isFinite(parsedOverride) && parsedOverride >= 1
      ? parsedOverride
      : Math.min(Math.max(1, cpuCount - 1), MAX_DEFAULT_WORKERS);

  return Math.max(1, Math.min(desired, Math.ceil(frameCount / MIN_FRAMES_PER_WORKER), frameCount));
}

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

  const proc = spawn(chromePath, args, { stdio: ["ignore", "pipe", "pipe"] });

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

/**
 * Builds the persistent HTML stage host document for a Chrome worker.
 *
 * @param {{ width: number, height: number, viewBox: number[] }} params
 * @returns {string}
 */
function buildHostHtml({ width, height, viewBox }) {
  const [vx, vy, vw, vh] = viewBox;
  return `<!doctype html>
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
}

/**
 * Launches an isolated headless Chrome instance ready to rasterize SVG frames.
 *
 * @param {{ chromePath: string, width: number, height: number, viewBox: number[], grainSvg?: string }} params
 * @returns {Promise<{ renderFrame: (frame: { bg: string, svg: string }) => Promise<Buffer>, close: () => void }>}
 */
async function createChromeWorker({ chromePath, width, height, viewBox, grainSvg }) {
  const userDataDir = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-chrome-"));
  let chromeProc = null;
  let client = null;
  let closed = false;

  const close = () => {
    if (closed) return;
    closed = true;
    if (client) client.close();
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
    const hostHtml = buildHostHtml({ width, height, viewBox });
    const { frameTree } = await client.send("Page.getFrameTree", {}, sessionId);
    await client.send("Page.setDocumentContent", { frameId: frameTree.frame.id, html: hostHtml }, sessionId);

    await client.send(
      "Runtime.evaluate",
      { expression: `window.__setGrain(${JSON.stringify(grainSvg || "")})`, awaitPromise: false },
      sessionId
    );

    const renderFrame = async (frame) => {
      await client.send(
        "Runtime.evaluate",
        {
          expression: `window.__setFrame(${JSON.stringify(frame.bg)}, ${JSON.stringify(frame.svg)})`,
          awaitPromise: true
        },
        sessionId
      );
      const { data } = await client.send("Page.captureScreenshot", { format: "png", fromSurface: true }, sessionId);
      return Buffer.from(data, "base64");
    };

    return { renderFrame, close };
  } catch (err) {
    close();
    throw err;
  }
}

/**
 * Coordinates parallel frame rendering across workers with bounded lookahead and strict in-order writes.
 *
 * @template T
 * @param {{
 *   frames: T[],
 *   workers: Array<{ renderFrame: (frame: T) => Promise<Buffer> }>,
 *   writeFrame: (buf: Buffer, frameIndex: number) => Promise<void> | void,
 *   maxLookahead?: number
 * }} params
 * @returns {Promise<void>}
 */
export async function renderFramesParallel({ frames, workers, writeFrame, maxLookahead = workers.length * 2 }) {
  if (!frames || frames.length === 0) return;
  if (!workers || workers.length === 0) {
    throw new Error("At least one worker is required to render frames");
  }

  const effectiveLookahead = Math.max(1, maxLookahead);
  let nextIndex = 0;
  let nextWriteIdx = 0;
  /** @type {Map<number, Buffer>} */
  const readyFrames = new Map();
  let aborted = false;
  /** @type {unknown} */
  let firstError = null;
  /** @type {Array<() => void>} */
  let waiters = [];
  let flushing = false;
  let flushPromise = Promise.resolve();

  const wakeWaiters = () => {
    if (waiters.length === 0) return;
    const pending = waiters;
    waiters = [];
    for (const resolve of pending) resolve();
  };

  const abort = (err) => {
    if (firstError === null) firstError = err;
    aborted = true;
    wakeWaiters();
  };

  const triggerFlush = () => {
    if (flushing || aborted) return;
    flushing = true;
    flushPromise = (async () => {
      try {
        while (!aborted && readyFrames.has(nextWriteIdx)) {
          const idx = nextWriteIdx;
          const buf = readyFrames.get(idx);
          readyFrames.delete(idx);
          await writeFrame(buf, idx);
          nextWriteIdx += 1;
          wakeWaiters();
        }
      } catch (err) {
        abort(err);
      } finally {
        flushing = false;
      }
    })();
  };

  const runWorkerLoop = async (worker) => {
    try {
      while (!aborted) {
        while (!aborted && nextIndex < frames.length && nextIndex - nextWriteIdx >= effectiveLookahead) {
          await new Promise((resolve) => {
            waiters.push(() => resolve(undefined));
          });
        }
        if (aborted || nextIndex >= frames.length) return;

        const idx = nextIndex;
        nextIndex += 1;
        const buf = await worker.renderFrame(frames[idx]);
        if (aborted) return;

        readyFrames.set(idx, buf);
        triggerFlush();
      }
    } catch (err) {
      abort(err);
    }
  };

  await Promise.all(workers.map(runWorkerLoop));
  await flushPromise;

  if (firstError !== null) {
    throw firstError;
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
  const workerCount = resolveWorkerCount(frames.length, { manifestWorkers: manifest.workers });
  /** @type {Array<{ renderFrame: (frame: { bg: string, svg: string }) => Promise<Buffer>, close: () => void }>} */
  const workers = [];
  let ffmpegProc = null;

  const cleanup = () => {
    if (ffmpegProc && ffmpegProc.exitCode === null && !ffmpegProc.killed) {
      try {
        ffmpegProc.kill("SIGKILL");
      } catch {
        // ignore
      }
    }
    for (const worker of workers) {
      worker.close();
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

  // Encode lossless `yuv444p` intermediate MKV into `.tmp.mkv` first, then atomically rename so
  // an interrupted run never leaves a corrupt file that satisfies VideoRenderer's cache check.
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  const tmpOutPath = `${outPath}.tmp.mkv`;

  try {
    await Promise.all(
      Array.from({ length: workerCount }, async () => {
        const worker = await createChromeWorker({ chromePath, width, height, viewBox, grainSvg });
        workers.push(worker);
      })
    );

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
        if (code === 0) resolve(undefined);
        else reject(new Error(`ffmpeg exited with code ${code}: ${ffmpegStderr}`));
      });
    });

    const writeFrame = async (buf) => {
      if (ffmpegProc.exitCode !== null || ffmpegProc.killed) {
        throw new Error("ffmpeg exited before all frames were written");
      }
      if (!ffmpegProc.stdin.write(buf)) {
        await new Promise((resolve, reject) => {
          const onDrain = () => {
            ffmpegProc.off("exit", onExit);
            ffmpegProc.stdin.off("error", onError);
            resolve(undefined);
          };
          const onExit = (code) => {
            ffmpegProc.stdin.off("drain", onDrain);
            ffmpegProc.stdin.off("error", onError);
            reject(new Error(`ffmpeg exited (${code}) while draining stdin`));
          };
          const onError = (err) => {
            ffmpegProc.stdin.off("drain", onDrain);
            ffmpegProc.off("exit", onExit);
            reject(err);
          };
          ffmpegProc.stdin.once("drain", onDrain);
          ffmpegProc.once("exit", onExit);
          ffmpegProc.stdin.once("error", onError);
        });
      }
    };

    await renderFramesParallel({ frames, workers, writeFrame });

    ffmpegProc.stdin.end();
    await ffmpegDone;
    fs.renameSync(tmpOutPath, outPath);
  } catch (err) {
    try {
      fs.rmSync(tmpOutPath, { force: true });
    } catch {
      // ignore cleanup error
    }
    throw err;
  } finally {
    cleanup();
  }
}

const isMain = process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href;
if (isMain) {
  run()
    .then(() => process.exit(0))
    .catch((err) => {
      console.error(err.stack || err.message || String(err));
      process.exit(1);
    });
}
