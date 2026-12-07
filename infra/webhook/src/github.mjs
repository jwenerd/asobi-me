import crypto from "node:crypto";

const API_BASE = "https://api.github.com";

function base64Url(input) {
  return Buffer.from(input).toString("base64url");
}

/**
 * Signs a short-lived RS256 GitHub App JWT.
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

async function ghFetch(path, { method = "GET", token, body, accept = "application/vnd.github+json" } = {}) {
  const maxAttempts = 3;
  let lastError;

  for (let attempt = 1; attempt <= maxAttempts; attempt += 1) {
    try {
      const res = await fetch(`${API_BASE}${path}`, {
        method,
        headers: {
          Accept: accept,
          Authorization: `Bearer ${token}`,
          Connection: "close",
          "User-Agent": "asobi-agent-webhook",
          "X-GitHub-Api-Version": "2022-11-28",
          ...(body ? { "Content-Type": "application/json" } : {})
        },
        body: body ? JSON.stringify(body) : undefined
      });

      if (!res.ok) {
        const text = await res.text();
        throw new Error(`GitHub API ${method} ${path} failed (${res.status}): ${text}`);
      }
      return res.status === 204 ? null : res.json();
    } catch (err) {
      lastError = err;
      const isTransientNetwork = err?.name === "TypeError" || /fetch failed|UND_ERR_SOCKET|ECONNRESET/i.test(String(err?.message));
      if (!isTransientNetwork || attempt === maxAttempts) {
        throw err;
      }
      await new Promise((r) => setTimeout(r, 300 * attempt));
    }
  }
  throw lastError;
}

/**
 * Obtains a short-lived installation token for `owner/repo`.
 */
export async function getInstallationToken({ appId, privateKeyPem, repoSlug, installationId }) {
  const jwt = createAppJwt(appId, privateKeyPem);
  let targetId = installationId;

  if (!targetId) {
    const install = await ghFetch(`/repos/${repoSlug}/installation`, { token: jwt });
    targetId = install.id;
  }

  const data = await ghFetch(`/app/installations/${targetId}/access_tokens`, {
    method: "POST",
    token: jwt
  });
  return data.token;
}

export async function getPullRequest({ repoSlug, prNumber, token }) {
  return ghFetch(`/repos/${repoSlug}/pulls/${prNumber}`, { token });
}

export async function addReaction({ repoSlug, issueNumber, commentId, content = "eyes", token }) {
  const path = commentId
    ? `/repos/${repoSlug}/issues/comments/${commentId}/reactions`
    : `/repos/${repoSlug}/issues/${issueNumber}/reactions`;
  return ghFetch(path, { method: "POST", token, body: { content } });
}

export async function addLabel({ repoSlug, issueNumber, label, token }) {
  return ghFetch(`/repos/${repoSlug}/issues/${issueNumber}/labels`, {
    method: "POST",
    token,
    body: { labels: [label] }
  });
}

export async function createComment({ repoSlug, issueNumber, body, token }) {
  return ghFetch(`/repos/${repoSlug}/issues/${issueNumber}/comments`, {
    method: "POST",
    token,
    body: { body }
  });
}

export async function updateComment({ repoSlug, commentId, body, token }) {
  return ghFetch(`/repos/${repoSlug}/issues/comments/${commentId}`, {
    method: "PATCH",
    token,
    body: { body }
  });
}

export async function removeLabel({ repoSlug, issueNumber, label, token }) {
  return ghFetch(`/repos/${repoSlug}/issues/${issueNumber}/labels/${encodeURIComponent(label)}`, {
    method: "DELETE",
    token
  });
}
