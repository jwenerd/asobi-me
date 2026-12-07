import assert from "node:assert/strict";
import crypto from "node:crypto";
import test from "node:test";

import { isRenderAffectingPath, parseSlashCommands, routeGitHubEvent } from "../src/router.mjs";
import { DeliveryDeduper, isAllowedActor, verifySignature } from "../src/verify.mjs";

test("verifySignature validates valid HMAC-SHA256 signatures and rejects invalid ones", () => {
  const secret = "super-secret-value";
  const rawBody = Buffer.from('{"hello":"world"}', "utf8");
  const digest = crypto.createHmac("sha256", secret).update(rawBody).digest("hex");

  assert.equal(verifySignature({ rawBody, signatureHeader: `sha256=${digest}`, secret }), true);
  assert.equal(verifySignature({ rawBody, signatureHeader: "sha256=0000", secret }), false);
  assert.equal(verifySignature({ rawBody, signatureHeader: "sha1=abc", secret }), false);
  assert.equal(verifySignature({ rawBody, signatureHeader: undefined, secret }), false);
});

test("isAllowedActor permits only jwenerd and rejects bots or other users", () => {
  assert.equal(isAllowedActor({ sender: { login: "jwenerd", type: "User" } }), true);
  assert.equal(isAllowedActor({ sender: { login: "asobi-agent[bot]", type: "Bot" } }), false);
  assert.equal(isAllowedActor({ sender: { login: "jwenerd", type: "Bot" } }), false);
  assert.equal(isAllowedActor({ sender: { login: "someone-else", type: "User" } }), false);
  assert.equal(isAllowedActor({}), false);
});

test("DeliveryDeduper remembers seen deliveries within TTL and expires old entries", () => {
  const deduper = new DeliveryDeduper({ ttlMs: 1000, maxEntries: 3 });
  assert.equal(deduper.seenBefore("d-1", 100), false);
  assert.equal(deduper.seenBefore("d-1", 500), true);
  assert.equal(deduper.seenBefore("d-1", 1200), false);
});

test("parseSlashCommands extracts commands, model overrides, and remaining prose", () => {
  const c1 = parseSlashCommands("/fast\n/build sequence\nMake it nocturnal with bioluminescent moss.");
  assert.equal(c1.modelOverride, "fast");
  assert.equal(c1.command, "build");
  assert.equal(c1.buildTarget, "sequence");
  assert.equal(c1.promptText, "Make it nocturnal with bioluminescent moss.");

  const c2 = parseSlashCommands("/skill sketch-grill\nLet us refine the palette");
  assert.equal(c2.command, "skill");
  assert.equal(c2.skillName, "sketch-grill");
  assert.equal(c2.promptText, "Let us refine the palette");

  const c3 = parseSlashCommands("/bank sketch\nSave for later");
  assert.equal(c3.command, "bank");
  assert.equal(c3.bankKind, "sketch");

  const c4 = parseSlashCommands("/model gemini-4-neon\n/preview");
  assert.equal(c4.modelOverride, "gemini-4-neon");
  assert.equal(c4.command, "preview");
  assert.equal(c4.resetSession, false);

  const c5 = parseSlashCommands("/fresh\n/fast\n/build sketch\nStart over cleanly");
  assert.equal(c5.resetSession, true);
  assert.equal(c5.modelOverride, "fast");
  assert.equal(c5.command, "build");
  assert.equal(c5.buildTarget, "sketch");
  assert.equal(c5.promptText, "Start over cleanly");
});

test("routeGitHubEvent routes Concept issues, /build upgrades, PR replies, locks, and PR close cleanup", () => {
  const newIssue = routeGitHubEvent({
    eventName: "issues",
    payload: {
      action: "opened",
      issue: { number: 12, body: "Rippling pond", labels: [{ name: "agent:concept" }] }
    }
  });
  assert.equal(newIssue.action, "dispatch");
  assert.equal(newIssue.jobType, "concept");
  assert.equal(newIssue.issueNumber, 12);

  const locked = routeGitHubEvent({
    eventName: "issue_comment",
    payload: {
      action: "created",
      issue: { number: 12, labels: [{ name: "agent:concept" }, { name: "agent:running" }] },
      comment: { id: 99, body: "Hello" }
    }
  });
  assert.equal(locked.action, "ignore");

  const buildUpgrade = routeGitHubEvent({
    eventName: "issue_comment",
    payload: {
      action: "created",
      issue: { number: 12, labels: [{ name: "agent:concept" }] },
      comment: { id: 101, body: "/build sketch\nUse a reel preset" }
    }
  });
  assert.equal(buildUpgrade.action, "dispatch");
  assert.equal(buildUpgrade.jobType, "build");
  assert.equal(buildUpgrade.command, "build_sketch");
  assert.equal(buildUpgrade.branch, "agent/issue-12");

  const prReply = routeGitHubEvent({
    eventName: "issue_comment",
    prHeadRef: "agent/issue-12",
    payload: {
      action: "created",
      issue: { number: 15, pull_request: { url: "..." }, labels: [] },
      comment: { id: 202, body: "/preview" }
    }
  });
  assert.equal(prReply.action, "dispatch");
  assert.equal(prReply.jobType, "build");
  assert.equal(prReply.command, "preview");
  assert.equal(prReply.prNumber, 15);

  const prClose = routeGitHubEvent({
    eventName: "pull_request",
    payload: {
      action: "closed",
      pull_request: { number: 15, head: { ref: "agent/issue-12" } }
    }
  });
  assert.equal(prClose.action, "cleanup_gcs");
  assert.equal(prClose.prefix, "pr-previews/pr-15/");
});

test("isRenderAffectingPath and push-to-main routing filter non-render commits cleanly", () => {
  assert.equal(isRenderAffectingPath("sketches/17-snowman-wave/sketch.rb"), true);
  assert.equal(isRenderAffectingPath("sequences/01-solar-greenhouse/scenes/dawn.rb"), true);
  assert.equal(isRenderAffectingPath("sketches/17-snowman-wave/SPEC.md"), false);
  assert.equal(isRenderAffectingPath("lib/studio/ease.rb"), false);
  assert.equal(isRenderAffectingPath("lib/studio/site_builder.rb"), false);
  assert.equal(isRenderAffectingPath("Gemfile.lock"), false);
  assert.equal(isRenderAffectingPath("assets/foo.png"), false);
  assert.equal(isRenderAffectingPath("README.md"), false);

  const renderPush = routeGitHubEvent({
    eventName: "push",
    payload: {
      ref: "refs/heads/main",
      after: "abc123",
      commits: [{ added: ["sketches/19-new/sketch.rb"], modified: [], removed: [] }]
    }
  });
  assert.equal(renderPush.action, "dispatch_render");
  assert.equal(renderPush.sha, "abc123");

  const docsPush = routeGitHubEvent({
    eventName: "push",
    payload: {
      ref: "refs/heads/main",
      after: "def456",
      commits: [{ added: [], modified: ["README.md", "sketches/17-snowman-wave/SPEC.md"], removed: [] }]
    }
  });
  assert.equal(docsPush.action, "ignore");

  const branchPush = routeGitHubEvent({
    eventName: "push",
    payload: {
      ref: "refs/heads/agent/issue-12",
      after: "ghi789",
      commits: [{ added: ["sketches/19-new/sketch.rb"], modified: [], removed: [] }]
    }
  });
  assert.equal(branchPush.action, "ignore");

  const deletedMain = routeGitHubEvent({
    eventName: "push",
    payload: {
      ref: "refs/heads/main",
      deleted: true
    }
  });
  assert.equal(deletedMain.action, "ignore");
});
