import assert from "node:assert/strict";
import crypto from "node:crypto";
import test from "node:test";

import { parseSlashCommands } from "../commands.mjs";
import { createAppJwt, createGitHubClient, ghFetch } from "../github.mjs";
import { createLogger, serializeError } from "../logger.mjs";
import { formatInitialStatusComment, STATUS_COMMENT_PREFIX } from "../status.mjs";

test("parseSlashCommands extracts modifiers, primary commands, and trailing prose", () => {
  const res = parseSlashCommands("\n/fast\n/fresh\n/build sequence\nGlow lanterns at dusk");
  assert.deepEqual(res, {
    command: "build",
    buildTarget: "sequence",
    bankKind: null,
    skillName: null,
    modelOverride: "fast",
    resetSession: true,
    promptText: "Glow lanterns at dusk"
  });

  const bareBuild = parseSlashCommands("/fast\n/build\nMake it 16s");
  assert.deepEqual(bareBuild, {
    command: "build",
    buildTarget: null,
    bankKind: null,
    skillName: null,
    modelOverride: "fast",
    resetSession: false,
    promptText: "Make it 16s"
  });

  const inlineBuild = parseSlashCommands("/build use square preset");
  assert.deepEqual(inlineBuild, {
    command: "build",
    buildTarget: null,
    bankKind: null,
    skillName: null,
    modelOverride: null,
    resetSession: false,
    promptText: "use square preset"
  });

  const skillRes = parseSlashCommands("/skill studio-ideas\nCapture this concept");
  assert.equal(skillRes.command, "skill");
  assert.equal(skillRes.skillName, "studio-ideas");
  assert.equal(skillRes.promptText, "Capture this concept");

  const invalidSkill = parseSlashCommands("/skill INVALID_NAME!\nKeep going");
  assert.equal(invalidSkill.command, null);
  assert.equal(invalidSkill.promptText, "/skill INVALID_NAME!\nKeep going");

  const buildThenFast = parseSlashCommands("/build\n/fast");
  assert.deepEqual(buildThenFast, {
    command: "build",
    buildTarget: null,
    bankKind: null,
    skillName: null,
    modelOverride: "fast",
    resetSession: false,
    promptText: ""
  });

  const inlineBuildFast = parseSlashCommands("/build /fast");
  assert.deepEqual(inlineBuildFast, {
    command: "build",
    buildTarget: null,
    bankKind: null,
    skillName: null,
    modelOverride: "fast",
    resetSession: false,
    promptText: ""
  });

  const inlineFastBuild = parseSlashCommands("/fast /build sequence Make it nocturnal");
  assert.deepEqual(inlineFastBuild, {
    command: "build",
    buildTarget: "sequence",
    bankKind: null,
    skillName: null,
    modelOverride: "fast",
    resetSession: false,
    promptText: "Make it nocturnal"
  });

  const inlineBuildSketchFast = parseSlashCommands("/build sketch /fast\nUse warm amber");
  assert.deepEqual(inlineBuildSketchFast, {
    command: "build",
    buildTarget: "sketch",
    bankKind: null,
    skillName: null,
    modelOverride: "fast",
    resetSession: false,
    promptText: "Use warm amber"
  });

  const neonBuild = parseSlashCommands("/neon\n/build sequence\nGo deeper on shading");
  assert.deepEqual(neonBuild, {
    command: "build",
    buildTarget: "sequence",
    bankKind: null,
    skillName: null,
    modelOverride: "neon",
    resetSession: false,
    promptText: "Go deeper on shading"
  });

  const inlineBuildNeon = parseSlashCommands("/build /neon");
  assert.deepEqual(inlineBuildNeon, {
    command: "build",
    buildTarget: null,
    bankKind: null,
    skillName: null,
    modelOverride: "neon",
    resetSession: false,
    promptText: ""
  });
});

test("parseSlashCommands matches standalone commands anywhere outside code, comments, and quotes", () => {
  const trailingBuild = parseSlashCommands("completely still\n\n/build");
  assert.deepEqual(trailingBuild, {
    command: "build",
    buildTarget: null,
    bankKind: null,
    skillName: null,
    modelOverride: null,
    resetSession: false,
    promptText: "completely still"
  });

  const middleBuild = parseSlashCommands("completely still\n/build\nkeep bg dark");
  assert.deepEqual(middleBuild, {
    command: "build",
    buildTarget: null,
    bankKind: null,
    skillName: null,
    modelOverride: null,
    resetSession: false,
    promptText: "completely still\nkeep bg dark"
  });

  const splitModifiers = parseSlashCommands("/fast\ncompletely still\n/build sketch");
  assert.deepEqual(splitModifiers, {
    command: "build",
    buildTarget: "sketch",
    bankKind: null,
    skillName: null,
    modelOverride: "fast",
    resetSession: false,
    promptText: "completely still"
  });

  const inlineAfterProse = parseSlashCommands("completely still\n/build use square preset");
  assert.deepEqual(inlineAfterProse, {
    command: "build",
    buildTarget: null,
    bankKind: null,
    skillName: null,
    modelOverride: null,
    resetSession: false,
    promptText: "completely still\nuse square preset"
  });

  const midSentence = parseSlashCommands("don't /build yet");
  assert.equal(midSentence.command, null);
  assert.equal(midSentence.promptText, "don't /build yet");

  const blockquote = parseSlashCommands("> /build\nLooks good");
  assert.equal(blockquote.command, null);
  assert.equal(blockquote.promptText, "> /build\nLooks good");

  const backtickFence = parseSlashCommands("Example:\n```\n/build\n```\nnot yet");
  assert.equal(backtickFence.command, null);
  assert.equal(backtickFence.promptText, "Example:\n```\n/build\n```\nnot yet");

  const tildeFence = parseSlashCommands("Example:\n~~~\n/fast\n/build\n~~~\nnot yet");
  assert.equal(tildeFence.command, null);
  assert.equal(tildeFence.modelOverride, null);
  assert.equal(tildeFence.promptText, "Example:\n~~~\n/fast\n/build\n~~~\nnot yet");

  const htmlComments = parseSlashCommands("<!-- /build -->\n<!--\n/build\n-->\njust notes");
  assert.equal(htmlComments.command, null);
  assert.equal(htmlComments.promptText, "<!-- /build -->\n<!--\n/build\n-->\njust notes");

  const unknownPath = parseSlashCommands("/tmp/output\ncheck this");
  assert.equal(unknownPath.command, null);
  assert.equal(unknownPath.promptText, "/tmp/output\ncheck this");
});

test("formatInitialStatusComment starts with STATUS_COMMENT_PREFIX", () => {
  const md = formatInitialStatusComment({ label: "build_sketch", jobType: "build" });
  assert.ok(md.startsWith(STATUS_COMMENT_PREFIX));
  assert.match(md, /`build_sketch`/);
  assert.match(md, /Queued on Cloud Run \(`build`\)/);
});

test("createLogger emits Cloud Logging JSON lines with child context and error serialization", () => {
  /** @type {string[]} */
  const outLines = [];
  /** @type {string[]} */
  const errLines = [];
  const log = createLogger(
    { component: "webhook", ignored: undefined },
    {
      writeOut: (line) => outLines.push(line),
      writeErr: (line) => errLines.push(line)
    }
  );

  log.info("Dispatched job", { issueNumber: 12, jobType: "build" });
  const child = log.child({ deliveryId: "del-1" });
  child.warn("Status comment skipped", { reason: "rate limit" });
  child.error("Dispatch failed", serializeError(new Error("boom")));

  assert.equal(outLines.length, 1);
  assert.equal(errLines.length, 2);

  const infoPayload = JSON.parse(outLines[0]);
  assert.deepEqual(infoPayload, {
    severity: "INFO",
    message: "Dispatched job",
    component: "webhook",
    issueNumber: 12,
    jobType: "build"
  });

  const warnPayload = JSON.parse(errLines[0]);
  assert.equal(warnPayload.severity, "WARNING");
  assert.equal(warnPayload.deliveryId, "del-1");
  assert.equal(warnPayload.reason, "rate limit");

  const errPayload = JSON.parse(errLines[1]);
  assert.equal(errPayload.severity, "ERROR");
  assert.equal(errPayload.error, "boom");
  assert.equal(errPayload.errorName, "Error");
  assert.equal(typeof errPayload.stack, "string");
});

test("createAppJwt signs a valid RS256 JWT with expected claims", () => {
  const { privateKey, publicKey } = crypto.generateKeyPairSync("rsa", { modulusLength: 2048 });
  const privatePem = privateKey.export({ type: "pkcs8", format: "pem" }).toString();

  const jwt = createAppJwt("12345", privatePem, 1_700_000_000);
  const [headerB64, payloadB64, sigB64] = jwt.split(".");

  const header = JSON.parse(Buffer.from(headerB64, "base64url").toString("utf8"));
  const payload = JSON.parse(Buffer.from(payloadB64, "base64url").toString("utf8"));
  assert.deepEqual(header, { alg: "RS256", typ: "JWT" });
  assert.deepEqual(payload, { iat: 1_699_999_940, exp: 1_700_000_540, iss: "12345" });

  const verified = crypto.verify(
    "RSA-SHA256",
    Buffer.from(`${headerB64}.${payloadB64}`),
    publicKey,
    Buffer.from(sigB64, "base64url")
  );
  assert.equal(verified, true);
});

test("ghFetch retries 429/5xx and timeout errors, respects Retry-After, and does not retry 404", async () => {
  /** @type {number[]} */
  const sleeps = [];
  const sleepImpl = async (/** @type {number} */ ms) => {
    sleeps.push(ms);
  };

  // 1. Retries 503 then 429 (with Retry-After: 2), succeeds on attempt 3
  let attempts = 0;
  const result = await ghFetch("/repos/o/r/issues/1", {
    token: "tok",
    userAgent: "test-agent",
    sleepImpl,
    fetchImpl: async (_url, init) => {
      attempts += 1;
      assert.ok(init?.signal instanceof AbortSignal);
      if (attempts === 1) {
        return new Response("upstream down", { status: 503 });
      }
      if (attempts === 2) {
        return new Response("rate limited", { status: 429, headers: { "retry-after": "2" } });
      }
      return new Response(JSON.stringify({ id: 1 }), { status: 200 });
    }
  });
  assert.deepEqual(result, { id: 1 });
  assert.equal(attempts, 3);
  assert.deepEqual(sleeps, [300, 2000]);

  // 2. Retries transient TimeoutError
  sleeps.length = 0;
  let timeoutAttempts = 0;
  const recovered = await ghFetch("/repos/o/r/issues/2", {
    token: "tok",
    sleepImpl,
    fetchImpl: async () => {
      timeoutAttempts += 1;
      if (timeoutAttempts === 1) {
        const err = new Error("timed out");
        err.name = "TimeoutError";
        throw err;
      }
      return new Response(null, { status: 204 });
    }
  });
  assert.equal(recovered, null);
  assert.equal(timeoutAttempts, 2);
  assert.deepEqual(sleeps, [300]);

  // 3. Does NOT retry 404, and client removeLabel/deleteComment ignore 404 cleanly
  let notFoundAttempts = 0;
  const client = createGitHubClient({
    userAgent: "asobi-test",
    sleepImpl,
    fetchImpl: async () => {
      notFoundAttempts += 1;
      return new Response("Not Found", { status: 404 });
    }
  });
  await client.removeLabel({ repoSlug: "o/r", issueNumber: 1, label: "agent:running", token: "tok" });
  await client.deleteComment({ repoSlug: "o/r", commentId: 99, token: "tok" });
  assert.equal(notFoundAttempts, 2);

  // 4. Non-JSON 200 body produces a clear error instead of raw JSON.parse failure
  await assert.rejects(
    () =>
      ghFetch("/repos/o/r/issues/3", {
        token: "tok",
        sleepImpl,
        fetchImpl: async () => new Response("<html>proxy error</html>", { status: 200 })
      }),
    /returned non-JSON body \(200\)/
  );

  // 5. updatePullRequest PATCHes /repos/.../pulls/<n> with provided fields
  /** @type {Array<{ url: string, method?: string, body?: string }>} */
  const patchCalls = [];
  const patchClient = createGitHubClient({
    userAgent: "asobi-test",
    sleepImpl,
    fetchImpl: async (url, init) => {
      patchCalls.push({ url: String(url), method: init?.method, body: String(init?.body ?? "") });
      return new Response(JSON.stringify({ number: 96, body: "updated" }), { status: 200 });
    }
  });
  await patchClient.updatePullRequest({
    repoSlug: "o/r",
    prNumber: 96,
    body: "Closes #95\n\n---\n\nDetails",
    token: "tok"
  });
  assert.equal(patchCalls.length, 1);
  assert.equal(patchCalls[0].url, "https://api.github.com/repos/o/r/pulls/96");
  assert.equal(patchCalls[0].method, "PATCH");
  assert.deepEqual(JSON.parse(patchCalls[0].body), { body: "Closes #95\n\n---\n\nDetails" });
});
