// Shared zero-dependency Chrome DevTools Protocol (CDP) helpers used by both
// `lib/studio/sequence/chrome_rasterizer.mjs` and `lib/studio/series_sheet.mjs`.
// Requires Node >= 22 for global WebSocket.

import { spawn } from "node:child_process";
import fs from "node:fs";

export const DEFAULT_CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";

export function resolveChrome() {
  const candidates = [
    process.env.CHROME_BIN,
    DEFAULT_CHROME,
    "/Applications/Chromium.app/Contents/MacOS/Chromium",
    "/usr/bin/google-chrome",
    "/usr/bin/chromium",
    "/usr/bin/chromium-browser"
  ].filter(Boolean);

  for (const candidate of candidates) {
    if (fs.existsSync(candidate)) return candidate;
  }
  throw new Error("Could not locate Chrome executable. Set CHROME_BIN to override.");
}

// Launches headless Chrome with an ephemeral DevTools port (`0`) and isolated temp profile,
// resolving once Chrome prints its `ws://` DevTools WebSocket endpoint.
export async function launchChrome(
  chromePath,
  userDataDir,
  {
    headed = process.env.CHROME_HEADED === "1",
    disableGpu = process.platform === "linux" || process.env.CHROME_DISABLE_GPU === "1"
  } = {}
) {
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
      reject(new Error(`Chrome exited prematurely (${code}). stderr:\n${stderr}`));
    });
  });

  return { proc, wsUrl };
}

/**
 * Safely closes a CDP client, terminates its Chrome child process, and removes its temp profile directory.
 * @param {{ proc?: import("node:child_process").ChildProcess, client?: CDPClient, userDataDir?: string }} [options]
 */
export function closeChrome({ proc, client, userDataDir } = {}) {
  try {
    client?.close();
  } catch {
    // ignore close errors
  }
  if (proc) {
    proc.stdout?.destroy();
    proc.stderr?.destroy();
    proc.unref?.();
    if (!proc.killed) {
      try {
        proc.kill("SIGKILL");
      } catch {
        // ignore kill errors
      }
    }
  }
  if (userDataDir) {
    try {
      fs.rmSync(userDataDir, { recursive: true, force: true });
    } catch {
      // ignore temp profile cleanup race after SIGKILL
    }
  }
}

export class CDPClient {
  constructor(wsUrl, { defaultTimeoutMs = 30000 } = {}) {
    this.ws = new WebSocket(wsUrl);
    this.nextId = 1;
    this.pending = new Map();
    this.defaultTimeoutMs = defaultTimeoutMs;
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
        const entry = this.pending.get(msg.id);
        this.pending.delete(msg.id);
        clearTimeout(entry.timer);
        if (msg.error) {
          entry.reject(new Error(`CDP error ${msg.error.code}: ${msg.error.message}`));
        } else {
          entry.resolve(msg.result);
        }
      }
    });

    const rejectAllPending = (reason) => {
      for (const entry of this.pending.values()) {
        clearTimeout(entry.timer);
        entry.reject(new Error(reason));
      }
      this.pending.clear();
    };
    this.ws.addEventListener("close", () => rejectAllPending("CDP WebSocket closed unexpectedly"));
    this.ws.addEventListener("error", (err) => rejectAllPending(`CDP WebSocket error: ${err?.message || err}`));
  }

  send(method, params = {}, sessionId = undefined, timeoutMs = this.defaultTimeoutMs) {
    const id = this.nextId++;
    const payload = { id, method, params };
    if (sessionId) payload.sessionId = sessionId;

    return new Promise((resolve, reject) => {
      const timer =
        timeoutMs && timeoutMs > 0
          ? setTimeout(() => {
              this.pending.delete(id);
              reject(new Error(`CDP command timed out after ${timeoutMs}ms: ${method}`));
            }, timeoutMs)
          : null;
      this.pending.set(id, { resolve, reject, timer });
      try {
        this.ws.send(JSON.stringify(payload));
      } catch (err) {
        clearTimeout(timer);
        this.pending.delete(id);
        reject(err);
      }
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
