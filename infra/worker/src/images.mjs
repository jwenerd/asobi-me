import fs from "node:fs";
import path from "node:path";

import { createLogger, serializeError } from "../../shared/logger.mjs";

const logger = createLogger({ component: "asobi-worker", module: "images" });

const ATTACHMENT_PATTERNS = [
  /!\[[^\]]*\]\((https:\/\/(?:github\.com\/user-attachments\/assets\/|private-user-images\.githubusercontent\.com\/)[^)\s]+)\)/g,
  /<img[^>]+src=["'](https:\/\/(?:github\.com\/user-attachments\/assets\/|private-user-images\.githubusercontent\.com\/)[^"'\s]+)["']/gi,
  /(https:\/\/github\.com\/user-attachments\/assets\/[a-zA-Z0-9-]+)/g
];

/** @type {Record<string, string>} */
const MIME_EXT = {
  "image/png": "png",
  "image/jpeg": "jpg",
  "image/jpg": "jpg",
  "image/webp": "webp",
  "image/gif": "gif",
  "image/svg+xml": "svg"
};

const RETRYABLE_STATUSES = new Set([429, 500, 502, 503, 504]);

/**
 * @param {number} ms
 * @returns {Promise<void>}
 */
function defaultSleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

/**
 * @param {string | null | undefined} markdown
 * @returns {string[]}
 */
export function extractAttachmentUrls(markdown) {
  const text = String(markdown ?? "");
  /** @type {Set<string>} */
  const urls = new Set();
  for (const regex of ATTACHMENT_PATTERNS) {
    regex.lastIndex = 0;
    let match = regex.exec(text);
    while (match !== null) {
      urls.add(match[1]);
      match = regex.exec(text);
    }
  }
  return [...urls];
}

/**
 * @param {{
 *   urls: string[],
 *   destDir: string,
 *   token?: string,
 *   fetchImpl?: typeof fetch,
 *   sleepImpl?: (ms: number) => Promise<void>,
 *   timeoutMs?: number,
 *   maxAttempts?: number,
 *   log?: import("../../shared/logger.mjs").Logger
 * }} params
 * @returns {Promise<string[]>}
 */
export async function downloadAttachments({
  urls,
  destDir,
  token,
  fetchImpl = fetch,
  sleepImpl = defaultSleep,
  timeoutMs = 20_000,
  maxAttempts = 2,
  log = logger
}) {
  if (!urls || urls.length === 0) return [];
  fs.mkdirSync(destDir, { recursive: true });

  /** @type {string[]} */
  const saved = [];
  for (let i = 0; i < urls.length; i += 1) {
    const url = urls[i];
    for (let attempt = 1; attempt <= maxAttempts; attempt += 1) {
      try {
        const res = await fetchImpl(url, {
          headers: token ? { Authorization: `Bearer ${token}` } : {},
          redirect: "follow",
          signal: AbortSignal.timeout(timeoutMs)
        });
        if (!res.ok) {
          if (RETRYABLE_STATUSES.has(res.status) && attempt < maxAttempts) {
            await sleepImpl(300 * attempt);
            continue;
          }
          log.warn("Failed to download attachment", { url, status: res.status });
          break;
        }

        const contentType = (res.headers.get("content-type") || "").split(";")[0].trim().toLowerCase();
        const ext = MIME_EXT[contentType] || "png";
        const filePath = path.join(destDir, `attachment-${i + 1}.${ext}`);
        const buf = Buffer.from(await res.arrayBuffer());
        fs.writeFileSync(filePath, buf);
        saved.push(filePath);
        break;
      } catch (err) {
        if (attempt < maxAttempts) {
          await sleepImpl(300 * attempt);
          continue;
        }
        log.warn("Error downloading attachment", { url, ...serializeError(err) });
      }
    }
  }
  return saved;
}
