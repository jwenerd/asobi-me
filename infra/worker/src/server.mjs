import http from "node:http";

import { createLogger, serializeError } from "../../shared/logger.mjs";
import { runCloudWorker } from "./run_agent.mjs";

const MAX_BODY_BYTES = 1024 * 1024;
const baseLogger = createLogger({ component: "asobi-worker-server" });

/**
 * @param {http.ServerResponse} res
 * @param {number} statusCode
 * @param {Record<string, unknown>} payload
 */
function sendJson(res, statusCode, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(statusCode, {
    "Content-Type": "application/json; charset=utf-8",
    "Content-Length": Buffer.byteLength(body)
  });
  res.end(body);
}

/**
 * @param {http.IncomingMessage} req
 * @returns {Promise<string>}
 */
function readRequestBody(req) {
  return new Promise((resolve, reject) => {
    /** @type {Buffer[]} */
    const chunks = [];
    let total = 0;

    req.on("data", (chunk) => {
      const buf = Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk);
      total += buf.length;
      if (total > MAX_BODY_BYTES) {
        reject(new Error("Request body too large"));
        req.destroy();
        return;
      }
      chunks.push(buf);
    });
    req.on("end", () => resolve(Buffer.concat(chunks).toString("utf8")));
    req.on("error", reject);
  });
}

/**
 * Creates the Cloud Run Service HTTP server wrapping `runCloudWorker`.
 * Runs with `requestTimeout = 0` so multi-minute builds are never cut off by Node's 5m default.
 *
 * @param {{ runWorker?: typeof runCloudWorker, log?: ReturnType<typeof createLogger> }} [options]
 */
export function createWorkerServer({ runWorker = runCloudWorker, log = baseLogger } = {}) {
  const server = http.createServer(async (req, res) => {
    const urlPath = (req.url || "/").split("?")[0];

    if (req.method === "GET" && (urlPath === "/healthz" || urlPath === "/")) {
      sendJson(res, 200, { status: "ok" });
      return;
    }

    if (req.method !== "POST" || urlPath !== "/run") {
      sendJson(res, 404, { error: "Not Found" });
      return;
    }

    /** @type {Record<string, any>} */
    let payload;
    try {
      const raw = await readRequestBody(req);
      payload = raw ? JSON.parse(raw) : {};
    } catch (err) {
      log.warn("Invalid worker request body", serializeError(err));
      sendJson(res, 400, { error: "Invalid JSON payload" });
      return;
    }

    if (!payload || typeof payload !== "object" || !(Number(payload.issueNumber) || Number(payload.prNumber))) {
      sendJson(res, 400, { error: "Missing required issueNumber or prNumber" });
      return;
    }

    try {
      const result = await runWorker(payload, { exitOnFailure: false });
      sendJson(res, 200, { ok: true, ...result });
    } catch (err) {
      // Unexpected setup error before runCloudWorker's internal try/catch (e.g. missing env secrets).
      log.error("Unhandled worker invocation error", serializeError(err));
      sendJson(res, 500, { error: err instanceof Error ? err.message : String(err) });
    }
  });

  server.requestTimeout = 0;
  server.keepAliveTimeout = 65_000;
  server.headersTimeout = 66_000;
  return server;
}

/**
 * Starts the HTTP server on `PORT` (default 8080) with graceful SIGTERM handling.
 *
 * @param {{ port?: number, runWorker?: typeof runCloudWorker, log?: ReturnType<typeof createLogger> }} [options]
 */
export function startWorkerServer({
  port = Number(process.env.PORT) || 8080,
  runWorker = runCloudWorker,
  log = baseLogger
} = {}) {
  const server = createWorkerServer({ runWorker, log });
  server.listen(port, "0.0.0.0", () => {
    log.info("Worker HTTP server listening", { port, service: process.env.K_SERVICE || undefined });
  });

  const shutdown = (/** @type {string} */ signal) => {
    log.info("Shutting down worker HTTP server", { signal });
    server.close(() => {
      process.exit(0);
    });
  };
  process.on("SIGTERM", () => shutdown("SIGTERM"));
  process.on("SIGINT", () => shutdown("SIGINT"));
  return server;
}
