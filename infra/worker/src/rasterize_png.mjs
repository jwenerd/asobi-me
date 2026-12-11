import { spawn } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

export function resolveChromeBin() {
  const candidates = [
    process.env.CHROME_BIN,
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/usr/bin/google-chrome",
    "/usr/bin/chromium",
    "/usr/bin/chromium-browser"
  ].filter(Boolean);

  for (const candidate of candidates) {
    if (fs.existsSync(candidate)) return candidate;
  }
  throw new Error("Could not locate Chrome/Chromium executable. Set CHROME_BIN to override.");
}

export function parseSvgDimensions(svgText, maxDim = 960) {
  let width = 800;
  let height = 800;

  const vbMatch = svgText.match(/viewBox=["']\s*[\d.-]+\s+[\d.-]+\s+([\d.]+)\s+([\d.]+)\s*["']/i);
  const wMatch = svgText.match(/<svg[^>]*\bwidth=["']\s*([\d.]+)/i);
  const hMatch = svgText.match(/<svg[^>]*\bheight=["']\s*([\d.]+)/i);

  if (wMatch && hMatch) {
    width = Number(wMatch[1]);
    height = Number(hMatch[1]);
  } else if (vbMatch) {
    width = Number(vbMatch[1]);
    height = Number(vbMatch[2]);
  }

  if (!Number.isFinite(width) || width <= 0) width = 800;
  if (!Number.isFinite(height) || height <= 0) height = 800;

  const scale = Math.min(1, maxDim / Math.max(width, height));
  return {
    width: Math.max(1, Math.round(width * scale)),
    height: Math.max(1, Math.round(height * scale))
  };
}

class CDPClient {
  /**
   * @param {string} wsUrl
   */
  constructor(wsUrl) {
    this.ws = new WebSocket(wsUrl);
    this.nextId = 1;
    /** @type {Map<number, { resolve: (value: any) => void, reject: (reason?: any) => void }>} */
    this.pending = new Map();
  }

  async connect() {
    await new Promise((resolve, reject) => {
      this.ws.addEventListener("open", () => resolve(undefined), { once: true });
      this.ws.addEventListener("error", (err) => reject(new Error(`WebSocket error: ${err}`)), { once: true });
    });

    this.ws.addEventListener("message", (event) => {
      const msg = JSON.parse(String(event.data));
      if (msg.id && this.pending.has(msg.id)) {
        const entry = this.pending.get(msg.id);
        this.pending.delete(msg.id);
        if (!entry) return;
        if (msg.error) entry.reject(new Error(msg.error.message || "CDP error"));
        else entry.resolve(msg.result);
      }
    });

    /** @param {string} reason */
    const rejectAllPending = (reason) => {
      for (const { reject } of this.pending.values()) {
        reject(new Error(reason));
      }
      this.pending.clear();
    };
    this.ws.addEventListener("close", () => rejectAllPending("CDP WebSocket closed unexpectedly"));
    this.ws.addEventListener("error", (err) => rejectAllPending(`CDP WebSocket error: ${err}`));
  }

  /**
   * @param {string} method
   * @param {Record<string, unknown>} [params]
   * @param {string} [sessionId]
   * @returns {Promise<any>}
   */
  send(method, params = {}, sessionId = undefined) {
    const id = this.nextId++;
    /** @type {Record<string, unknown>} */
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

export async function rasterizeSvgToPng({ svgPath, outPngPath, maxDim = 960 }) {
  const svgText = fs.readFileSync(svgPath, "utf8");
  const { width, height } = parseSvgDimensions(svgText, maxDim);
  const chromePath = resolveChromeBin();
  const userDataDir = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-png-"));

  const args = [
    "--headless=new",
    "--remote-debugging-port=0",
    "--disable-gpu",
    "--hide-scrollbars",
    "--no-first-run",
    "--no-default-browser-check",
    `--user-data-dir=${userDataDir}`
  ];
  if (process.env.CHROME_NO_SANDBOX === "1" || process.platform === "linux") {
    args.push("--no-sandbox", "--disable-dev-shm-usage");
  }
  args.push("about:blank");

  const proc = spawn(chromePath, args, { stdio: ["ignore", "pipe", "pipe"] });
  let cdp = null;

  try {
    const wsUrl = await new Promise((resolve, reject) => {
      let stderr = "";
      const timer = setTimeout(() => reject(new Error(`Timed out launching Chrome: ${stderr}`)), 15000);
      const onData = (chunk) => {
        stderr += chunk.toString("utf8");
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
        reject(new Error(`Chrome exited prematurely (${code}): ${stderr}`));
      });
    });

    cdp = new CDPClient(wsUrl);
    await cdp.connect();

    const { targetInfos } = await cdp.send("Target.getTargets");
    const pageTarget = targetInfos.find((t) => t.type === "page") || targetInfos[0];
    const { sessionId } = await cdp.send("Target.attachToTarget", {
      targetId: pageTarget.targetId,
      flatten: true
    });

    await cdp.send("Page.enable", {}, sessionId);
    await cdp.send(
      "Emulation.setDeviceMetricsOverride",
      { width, height, deviceScaleFactor: 1, mobile: false },
      sessionId
    );

    const html = `<!doctype html><html><head><meta charset="utf-8"><style>
      html, body { margin: 0; padding: 0; width: 100%; height: 100%; overflow: hidden; background: transparent; }
      svg { display: block; width: 100vw; height: 100vh; }
    </style></head><body>${svgText}</body></html>`;

    const { frameTree } = await cdp.send("Page.getFrameTree", {}, sessionId);
    await cdp.send("Page.setDocumentContent", { frameId: frameTree.frame.id, html }, sessionId);
    await new Promise((r) => setTimeout(r, 120));

    const { data } = await cdp.send("Page.captureScreenshot", { format: "png", fromSurface: true }, sessionId);

    fs.mkdirSync(path.dirname(outPngPath), { recursive: true });
    fs.writeFileSync(outPngPath, Buffer.from(data, "base64"));
    return { outPngPath, width, height };
  } finally {
    cdp?.close();
    if (proc.exitCode === null && proc.signalCode === null) {
      const exited = new Promise((resolve) => proc.once("exit", resolve));
      proc.kill("SIGKILL");
      await Promise.race([exited, new Promise((resolve) => setTimeout(resolve, 2000))]);
    }
    try {
      fs.rmSync(userDataDir, { recursive: true, force: true, maxRetries: 5, retryDelay: 100 });
    } catch {
      // Best-effort temp dir cleanup; never fail a completed screenshot.
    }
  }
}
