import crypto from "node:crypto";

const API_BASE = "https://api.github.com";
const DEFAULT_TIMEOUT_MS = 15_000;
const MAX_RETRY_AFTER_MS = 5_000;
const RETRYABLE_HTTP_STATUSES = new Set([429, 500, 502, 503, 504]);

/**
 * @param {string | Buffer} input
 * @returns {string}
 */
function base64Url(input) {
  return Buffer.from(input).toString("base64url");
}

/**
 * @param {number} ms
 * @returns {Promise<void>}
 */
function defaultSleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

/**
 * Parses a numeric `Retry-After` header (seconds) capped to `MAX_RETRY_AFTER_MS`.
 *
 * @param {Headers | null | undefined} headers
 * @param {number} fallbackMs
 * @returns {number}
 */
function retryDelayMs(headers, fallbackMs) {
  const raw = headers?.get?.("retry-after");
  if (raw) {
    const secs = Number(raw);
    if (Number.isFinite(secs) && secs >= 0) {
      return Math.min(Math.round(secs * 1000), MAX_RETRY_AFTER_MS);
    }
  }
  return fallbackMs;
}

/**
 * @param {unknown} err
 * @returns {boolean}
 */
function isTransientFetchError(err) {
  if (!(err instanceof Error)) return false;
  if (err.name === "TypeError" || err.name === "TimeoutError" || err.name === "AbortError") {
    return true;
  }
  return /fetch failed|UND_ERR_SOCKET|ECONNRESET|ETIMEDOUT|EAI_AGAIN/i.test(String(err.message));
}

/**
 * @param {string} message
 * @param {number} status
 * @returns {Error & { status?: number }}
 */
function createHttpError(message, status) {
  /** @type {Error & { status?: number }} */
  const err = new Error(message);
  err.status = status;
  return err;
}

/**
 * Signs a short-lived RS256 GitHub App JWT.
 *
 * @param {string | number} appId
 * @param {string} privateKeyPem
 * @param {number} [nowSec]
 * @returns {string}
 */
export function createAppJwt(appId, privateKeyPem, nowSec = Math.floor(Date.now() / 1000)) {
  const header = base64Url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const payload = base64Url(
    JSON.stringify({
      iat: nowSec - 60,
      exp: nowSec + 9 * 60,
      iss: String(appId).trim()
    })
  );
  const signingInput = `${header}.${payload}`;
  const signature = crypto.sign("RSA-SHA256", Buffer.from(signingInput), privateKeyPem).toString("base64url");
  return `${signingInput}.${signature}`;
}

/**
 * @typedef {object} GhFetchOptions
 * @property {string} [method]
 * @property {string} [token]
 * @property {unknown} [body]
 * @property {string} [accept]
 * @property {string} [userAgent]
 * @property {number} [timeoutMs]
 * @property {number} [maxAttempts]
 * @property {typeof fetch} [fetchImpl]
 * @property {(ms: number) => Promise<void>} [sleepImpl]
 */

/**
 * Calls the GitHub REST API with per-request timeout and retries on transient
 * network failures and retryable HTTP statuses (429, 5xx).
 *
 * @param {string} path
 * @param {GhFetchOptions} [options]
 * @returns {Promise<any>}
 */
export async function ghFetch(
  path,
  {
    method = "GET",
    token,
    body,
    accept = "application/vnd.github+json",
    userAgent = "asobi-agent",
    timeoutMs = DEFAULT_TIMEOUT_MS,
    maxAttempts = 3,
    fetchImpl = fetch,
    sleepImpl = defaultSleep
  } = {}
) {
  /** @type {unknown} */
  let lastError;

  for (let attempt = 1; attempt <= maxAttempts; attempt += 1) {
    try {
      const res = await fetchImpl(`${API_BASE}${path}`, {
        method,
        headers: {
          Accept: accept,
          Authorization: `Bearer ${token}`,
          Connection: "close",
          "User-Agent": userAgent,
          "X-GitHub-Api-Version": "2022-11-28",
          ...(body ? { "Content-Type": "application/json" } : {})
        },
        body: body ? JSON.stringify(body) : undefined,
        signal: AbortSignal.timeout(timeoutMs)
      });

      if (!res.ok) {
        const text = await res.text();
        const err = createHttpError(`GitHub API ${method} ${path} failed (${res.status}): ${text}`, res.status);
        if (RETRYABLE_HTTP_STATUSES.has(res.status) && attempt < maxAttempts) {
          lastError = err;
          await sleepImpl(retryDelayMs(res.headers, 300 * attempt));
          continue;
        }
        throw err;
      }

      if (res.status === 204) {
        return null;
      }

      const rawText = await res.text();
      if (!rawText) {
        return null;
      }
      try {
        return JSON.parse(rawText);
      } catch {
        throw createHttpError(
          `GitHub API ${method} ${path} returned non-JSON body (${res.status}): ${rawText.slice(0, 200)}`,
          res.status
        );
      }
    } catch (err) {
      lastError = err;
      if (!isTransientFetchError(err) || attempt === maxAttempts) {
        throw err;
      }
      await sleepImpl(300 * attempt);
    }
  }
  throw lastError;
}

/**
 * Checks whether an error returned by `ghFetch` represents HTTP 404.
 *
 * @param {unknown} err
 * @returns {boolean}
 */
function isNotFoundError(err) {
  if (err && typeof err === "object" && "status" in err && err.status === 404) {
    return true;
  }
  return err instanceof Error && err.message.includes("(404)");
}

/**
 * Creates a GitHub REST client bound to a specific User-Agent and transport options.
 *
 * @param {{ userAgent?: string, timeoutMs?: number, fetchImpl?: typeof fetch, sleepImpl?: (ms: number) => Promise<void> }} [defaults]
 */
export function createGitHubClient({
  userAgent = "asobi-agent",
  timeoutMs = DEFAULT_TIMEOUT_MS,
  fetchImpl = fetch,
  sleepImpl = defaultSleep
} = {}) {
  /**
   * @param {string} path
   * @param {GhFetchOptions} [options]
   */
  const request = (path, options = {}) =>
    ghFetch(path, {
      userAgent,
      timeoutMs,
      fetchImpl,
      sleepImpl,
      ...options
    });

  /**
   * Obtains a short-lived installation token for `owner/repo`.
   *
   * @param {{ appId: string | number, privateKeyPem: string, repoSlug: string, installationId?: string | number }} params
   * @returns {Promise<string>}
   */
  async function getInstallationToken({ appId, privateKeyPem, repoSlug, installationId }) {
    const jwt = createAppJwt(appId, privateKeyPem);
    let targetId = installationId;
    if (!targetId) {
      const install = await request(`/repos/${repoSlug}/installation`, { token: jwt });
      targetId = install.id;
    }
    const data = await request(`/app/installations/${targetId}/access_tokens`, {
      method: "POST",
      token: jwt
    });
    return data.token;
  }

  /**
   * @param {{ repoSlug: string, issueNumber: number, token: string }} params
   */
  async function getIssue({ repoSlug, issueNumber, token }) {
    return request(`/repos/${repoSlug}/issues/${issueNumber}`, { token });
  }

  /**
   * @param {{ repoSlug: string, commentId: number, token: string }} params
   */
  async function getComment({ repoSlug, commentId, token }) {
    return request(`/repos/${repoSlug}/issues/comments/${commentId}`, { token });
  }

  /**
   * @param {{ repoSlug: string, issueNumber: number, token: string, maxPages?: number }} params
   */
  async function listIssueComments({ repoSlug, issueNumber, token, maxPages = 10 }) {
    const all = [];
    for (let page = 1; page <= maxPages; page += 1) {
      const batch = await request(`/repos/${repoSlug}/issues/${issueNumber}/comments?per_page=100&page=${page}`, {
        token
      });
      if (!Array.isArray(batch) || batch.length === 0) break;
      all.push(...batch);
      if (batch.length < 100) break;
    }
    return all;
  }

  /**
   * @param {{ repoSlug: string, prNumber: number, token: string }} params
   */
  async function getPullRequest({ repoSlug, prNumber, token }) {
    return request(`/repos/${repoSlug}/pulls/${prNumber}`, { token });
  }

  /**
   * @param {{ repoSlug: string, issueNumber: number, body: string, token: string }} params
   */
  async function createComment({ repoSlug, issueNumber, body, token }) {
    return request(`/repos/${repoSlug}/issues/${issueNumber}/comments`, {
      method: "POST",
      token,
      body: { body }
    });
  }

  /**
   * @param {{ repoSlug: string, commentId: number, body: string, token: string }} params
   */
  async function updateComment({ repoSlug, commentId, body, token }) {
    return request(`/repos/${repoSlug}/issues/comments/${commentId}`, {
      method: "PATCH",
      token,
      body: { body }
    });
  }

  /**
   * @param {{ repoSlug: string, commentId: number, token: string }} params
   */
  async function deleteComment({ repoSlug, commentId, token }) {
    try {
      await request(`/repos/${repoSlug}/issues/comments/${commentId}`, {
        method: "DELETE",
        token
      });
    } catch (err) {
      if (!isNotFoundError(err)) {
        throw err;
      }
    }
  }

  /**
   * @param {{ repoSlug: string, issueNumber: number, labels: string[], token: string }} params
   */
  async function addLabels({ repoSlug, issueNumber, labels, token }) {
    return request(`/repos/${repoSlug}/issues/${issueNumber}/labels`, {
      method: "POST",
      token,
      body: { labels }
    });
  }

  /**
   * @param {{ repoSlug: string, issueNumber: number, label: string, token: string }} params
   */
  async function addLabel({ repoSlug, issueNumber, label, token }) {
    return addLabels({ repoSlug, issueNumber, labels: [label], token });
  }

  /**
   * @param {{ repoSlug: string, issueNumber: number, label: string, token: string }} params
   */
  async function removeLabel({ repoSlug, issueNumber, label, token }) {
    try {
      await request(`/repos/${repoSlug}/issues/${issueNumber}/labels/${encodeURIComponent(label)}`, {
        method: "DELETE",
        token
      });
    } catch (err) {
      if (!isNotFoundError(err)) {
        throw err;
      }
    }
  }

  /**
   * @param {{ repoSlug: string, issueNumber: number, commentId?: number | null, content?: string, token: string }} params
   */
  async function addReaction({ repoSlug, issueNumber, commentId, content = "eyes", token }) {
    const path = commentId
      ? `/repos/${repoSlug}/issues/comments/${commentId}/reactions`
      : `/repos/${repoSlug}/issues/${issueNumber}/reactions`;
    return request(path, { method: "POST", token, body: { content } });
  }

  /**
   * @param {{ repoSlug: string, issueNumber: number, commentId?: number | null, nextReaction: string, token: string }} params
   */
  async function swapReaction({ repoSlug, issueNumber, commentId, nextReaction, token }) {
    const base = commentId
      ? `/repos/${repoSlug}/issues/comments/${commentId}/reactions`
      : `/repos/${repoSlug}/issues/${issueNumber}/reactions`;

    try {
      const reactions = await request(`${base}?per_page=100`, { token });
      const eyeReactions = reactions.filter(
        (/** @type {{ content?: string, user?: { type?: string } }} */ r) =>
          r.content === "eyes" && r.user?.type === "Bot"
      );
      for (const r of eyeReactions) {
        await request(`${base}/${r.id}`, { method: "DELETE", token }).catch(() => {});
      }
    } catch {
      // Non-fatal: still add final reaction.
    }

    return request(base, { method: "POST", token, body: { content: nextReaction } });
  }

  /**
   * @param {{ repoSlug: string, branch: string, token: string }} params
   */
  async function findOpenPrForBranch({ repoSlug, branch, token }) {
    const owner = repoSlug.split("/")[0];
    const prs = await request(`/repos/${repoSlug}/pulls?state=open&head=${encodeURIComponent(`${owner}:${branch}`)}`, {
      token
    });
    return prs[0] ?? null;
  }

  /**
   * @param {{ repoSlug: string, title: string, head: string, base?: string, body: string, draft?: boolean, token: string }} params
   */
  async function createPullRequest({ repoSlug, title, head, base = "main", body, draft = true, token }) {
    return request(`/repos/${repoSlug}/pulls`, {
      method: "POST",
      token,
      body: { title, head, base, body, draft }
    });
  }

  /**
   * @param {{ repoSlug: string, prNumber: number, body?: string, title?: string, token: string }} params
   */
  async function updatePullRequest({ repoSlug, prNumber, body, title, token }) {
    /** @type {Record<string, unknown>} */
    const patch = {};
    if (body !== undefined) patch.body = body;
    if (title !== undefined) patch.title = title;
    return request(`/repos/${repoSlug}/pulls/${prNumber}`, {
      method: "PATCH",
      token,
      body: patch
    });
  }

  return {
    createAppJwt,
    request,
    getInstallationToken,
    getIssue,
    getComment,
    listIssueComments,
    getPullRequest,
    createComment,
    updateComment,
    deleteComment,
    addLabel,
    addLabels,
    removeLabel,
    addReaction,
    swapReaction,
    findOpenPrForBranch,
    createPullRequest,
    updatePullRequest
  };
}
