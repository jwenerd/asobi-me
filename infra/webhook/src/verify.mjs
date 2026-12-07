import crypto from "node:crypto";

/**
 * Verifies GitHub's `X-Hub-Signature-256` HMAC-SHA256 webhook signature in constant time.
 */
export function verifySignature({ rawBody, signatureHeader, secret }) {
  if (!secret || !signatureHeader || typeof signatureHeader !== "string") {
    return false;
  }
  if (!signatureHeader.startsWith("sha256=")) {
    return false;
  }

  const bodyBuf = Buffer.isBuffer(rawBody) ? rawBody : Buffer.from(String(rawBody ?? ""), "utf8");
  const expectedHex = crypto.createHmac("sha256", secret).update(bodyBuf).digest("hex");
  const expectedBuf = Buffer.from(`sha256=${expectedHex}`, "utf8");
  const actualBuf = Buffer.from(signatureHeader.trim(), "utf8");

  if (expectedBuf.length !== actualBuf.length) {
    return false;
  }
  return crypto.timingSafeEqual(expectedBuf, actualBuf);
}

/**
 * Strict allowlist & bot-loop prevention: accepts only the configured GitHub user
 * and rejects any bot / GitHub App actors.
 */
export function isAllowedActor(payload, allowedLogin = "jwenerd") {
  const sender = payload?.sender;
  if (!sender || typeof sender.login !== "string") {
    return false;
  }
  if (sender.type === "Bot" || sender.login.endsWith("[bot]")) {
    return false;
  }
  return sender.login === allowedLogin;
}

/**
 * Bounded in-memory deduplicator for `X-GitHub-Delivery` UUIDs across warm Cloud Run instances.
 */
export class DeliveryDeduper {
  constructor({ ttlMs = 10 * 60 * 1000, maxEntries = 500 } = {}) {
    this.ttlMs = ttlMs;
    this.maxEntries = maxEntries;
    this.seen = new Map();
  }

  /**
   * Returns true if this delivery ID has already been processed within the TTL window.
   * Records unseen IDs immediately.
   */
  seenBefore(deliveryId, now = Date.now()) {
    if (!deliveryId) return false;

    for (const [id, expiresAt] of this.seen.entries()) {
      if (expiresAt <= now) {
        this.seen.delete(id);
      } else {
        break;
      }
    }

    const existing = this.seen.get(deliveryId);
    if (existing && existing > now) {
      return true;
    }

    if (this.seen.size >= this.maxEntries) {
      const oldestKey = this.seen.keys().next().value;
      if (oldestKey !== undefined) this.seen.delete(oldestKey);
    }

    this.seen.set(deliveryId, now + this.ttlMs);
    return false;
  }
}
