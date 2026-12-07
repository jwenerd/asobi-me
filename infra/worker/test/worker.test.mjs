import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import test from "node:test";

import { parseSlashCommands, resolveModel } from "../src/commands.mjs";
import { contentTypeFor, publicGcsUrl } from "../src/gcs.mjs";
import { parseGeminiOutput, runGeminiWithSession } from "../src/gemini.mjs";
import { detectPieceFromPaths, parsePorcelainFiles } from "../src/git.mjs";
import { downloadAttachments, extractAttachmentUrls } from "../src/images.mjs";
import {
  buildAgentPrompt,
  buildRepoMap,
  buildResumePrompt,
  ensureUxFooter,
  formatTurnFooter,
  resolveSkillPaths,
  stripTrailingUxFooter
} from "../src/prompts.mjs";
import { parseSvgDimensions } from "../src/rasterize_png.mjs";
import { hasGeminiChatFiles, resolveSessionKey } from "../src/sessions.mjs";
import { createGeminiStreamParser, formatDuration, formatToolActivity, StatusTracker } from "../src/status.mjs";

test("resolveModel selects Pro defaults, FAST_MODEL on /fast, and explicit overrides", () => {
  const env = {
    CONCEPT_MODEL: "gemini-4-neon",
    BUILD_MODEL: "gemini-4-neon",
    FAST_MODEL: "gemini-4-hydrogen"
  };

  assert.equal(resolveModel({ jobType: "concept", modelOverride: "", env }), "gemini-4-neon");
  assert.equal(resolveModel({ jobType: "build", modelOverride: "", env }), "gemini-4-neon");
  assert.equal(resolveModel({ jobType: "concept", modelOverride: "fast", env }), "gemini-4-hydrogen");
  assert.equal(resolveModel({ jobType: "build", modelOverride: "gemini-custom", env }), "gemini-custom");
});

test("parseSlashCommands handles /build, /bank, /fast, /fresh, and /preview", () => {
  const res = parseSlashCommands("/fast\n/fresh\n/build sketch\nKeep strokes crisp");
  assert.equal(res.modelOverride, "fast");
  assert.equal(res.resetSession, true);
  assert.equal(res.command, "build");
  assert.equal(res.buildTarget, "sketch");
  assert.equal(res.promptText, "Keep strokes crisp");
});

test("extractAttachmentUrls finds GitHub user-attachments and private-user-images URLs", () => {
  const md = `
Here is my inspo:
![inspo](https://github.com/user-attachments/assets/1234-abcd-5678)
<img src="https://private-user-images.githubusercontent.com/999/test.png?jwt=abc" />
And a normal link [repo](https://github.com/jwenerd/asobi-me).
`;
  const urls = extractAttachmentUrls(md);
  assert.deepEqual(urls, [
    "https://github.com/user-attachments/assets/1234-abcd-5678",
    "https://private-user-images.githubusercontent.com/999/test.png?jwt=abc"
  ]);
});

test("downloadAttachments saves fetched bytes with extension from Content-Type", async () => {
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-img-test-"));
  try {
    const fakeFetch = async () => new Response(Buffer.from([137, 80, 78, 71]), {
      status: 200,
      headers: { "content-type": "image/png" }
    });
    const saved = await downloadAttachments({
      urls: ["https://github.com/user-attachments/assets/abc"],
      destDir: tmpDir,
      token: "ghs_test",
      fetchImpl: fakeFetch
    });
    assert.equal(saved.length, 1);
    assert.ok(saved[0].endsWith("attachment-1.png"));
    assert.equal(fs.existsSync(saved[0]), true);
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
});

test("contentTypeFor and publicGcsUrl map preview asset types accurately", () => {
  assert.equal(contentTypeFor("index.html"), "text/html; charset=utf-8");
  assert.equal(contentTypeFor("preview.svg"), "image/svg+xml");
  assert.equal(contentTypeFor("preview-thumb.png"), "image/png");
  assert.equal(contentTypeFor("clip.mp4"), "video/mp4");
  assert.equal(
    publicGcsUrl("asobi-me-agent-previews", "pr-previews/pr-7/index.html"),
    "https://storage.googleapis.com/asobi-me-agent-previews/pr-previews/pr-7/index.html"
  );
});

test("parseSvgDimensions scales large SVGs down cleanly to maxDim", () => {
  const dims = parseSvgDimensions('<svg viewBox="0 0 1080 1920"></svg>', 960);
  assert.deepEqual(dims, { width: 540, height: 960 });

  const small = parseSvgDimensions('<svg width="400" height="300"></svg>', 960);
  assert.deepEqual(small, { width: 400, height: 300 });
});

test("buildAgentPrompt injects Headless Overrides, UX Contract, skills, and attachments", () => {
  assert.deepEqual(resolveSkillPaths({ mode: "bank" }), [".agents/skills/studio-ideas/SKILL.md"]);
  assert.deepEqual(resolveSkillPaths({ mode: "build_sequence" }), [
    ".agents/skills/sequence-build/SKILL.md",
    ".agents/skills/studio-sequences/SKILL.md"
  ]);
  assert.deepEqual(
    resolveSkillPaths({ mode: "pr_iterate", existingBranchFiles: ["sketches/19-leek/sketch.rb"] }),
    [".agents/skills/sketch-build/SKILL.md", ".agents/skills/asobi/SKILL.md"]
  );
  assert.deepEqual(
    resolveSkillPaths({ mode: "pr_iterate", existingBranchFiles: ["sequences/04-test/sequence.rb"] }),
    [".agents/skills/sequence-build/SKILL.md", ".agents/skills/studio-sequences/SKILL.md"]
  );

  const prompt = buildAgentPrompt({
    mode: "concept",
    issue: { number: 7, title: "Test", user: { login: "jwenerd" }, body: "Glow moss" },
    comments: [],
    attachmentPaths: ["/tmp/attachments/attachment-1.png"],
    triggerBody: "Glow moss"
  });

  assert.match(prompt, /Headless Cloud Run Overrides/);
  assert.match(prompt, /NEVER launch `bin\/live`/);
  assert.match(prompt, /Conversational UX Contract/);
  assert.match(prompt, /### What I did/);
  assert.match(prompt, /### Next steps \/ Options/);
  assert.match(prompt, /attachment-1\.png/);

  const footer = formatTurnFooter({ summaryBullets: ["Did X"], options: ["Try `/preview`"] });
  assert.match(footer, /### What I did/);
  assert.match(footer, /- Did X/);
  assert.match(footer, /Try `\/preview`/);
});

test("formatDuration and StatusTracker render elapsed milestones, heartbeat, and final timing", async () => {
  assert.equal(formatDuration(450), "0s");
  assert.equal(formatDuration(12400), "12s");
  assert.equal(formatDuration(85000), "1m 25s");
  assert.equal(formatDuration(3720000), "1h 2m");

  const updates = [];
  const tracker = new StatusTracker({
    command: "build_sequence",
    model: "gemini-4-neon",
    startedAtMs: 1000,
    logUrl: "https://console.cloud.google.com/logs/test",
    onUpdate: async (body) => {
      updates.push(body);
    }
  });

  await tracker.startStep("Cloning repository & reading thread", 2000);
  await tracker.startStep("Running Gemini (gemini-4-neon)", 6000);
  await tracker.flush(21000);

  assert.equal(updates.length, 3);
  assert.match(updates[2], /👀 \*\*Working on it\*\* — `build_sequence` \(`gemini-4-neon`\)/);
  assert.match(updates[2], /- ✅ Cloning repository & reading thread \(`4s`\)/);
  assert.match(updates[2], /- 🔄 Running Gemini \(gemini-4-neon\) \(`15s` elapsed\)/);
  assert.match(updates[2], /Elapsed: 20s · \[Live Cloud Run logs\]/);

  assert.equal(tracker.formatFinalTiming(86000), "_Completed in 1m 25s · `gemini-4-neon`_");
  assert.equal(tracker.formatFinalTiming(86000, { includeModel: false }), "_Completed in 1m 25s_");
});

test("formatToolActivity, createGeminiStreamParser, and StatusTracker track streamed tool calls", async () => {
  assert.equal(formatToolActivity("read_file", { file_path: "/tmp/asobi-work-7/repo/Gemfile" }), "Read `Gemfile`");
  assert.equal(formatToolActivity("write_file", { file_path: "sketches/18-saguaro/sketch.rb" }), "Write `sketches/18-saguaro/sketch.rb`");
  assert.equal(formatToolActivity("replace", { file_path: "SPEC.md" }), "Edit `SPEC.md`");
  assert.equal(formatToolActivity("run_shell_command", { command: "bundle exec bin/rubocop" }), "Run `bundle exec bin/rubocop`");
  assert.equal(formatToolActivity("custom_tool", {}), "Tool `custom_tool`");

  const updates = [];
  const tracker = new StatusTracker({
    command: "build_sketch",
    model: "gemini-4-neon",
    startedAtMs: 1000,
    minUpdateIntervalMs: 8000,
    onUpdate: async (body) => {
      updates.push(body);
    }
  });

  await tracker.startStep("Running Gemini (gemini-4-neon)", 2000);
  tracker.recordToolUse({ toolId: "c1", toolName: "read_file", parameters: { file_path: "AGENTS.md" } }, 3000);
  tracker.recordToolResult({ toolId: "c1", status: "success" }, 4000);
  tracker.recordToolUse({ toolId: "c2", toolName: "run_shell_command", parameters: { command: "bin/rubocop" } }, 11000);
  await tracker.flush(12000);

  const latest = updates.at(-1);
  assert.match(latest, /- 🔄 Running Gemini \(gemini-4-neon\) \(`10s` elapsed · 2 tools\)/);
  assert.match(latest, /  - ✅ Read `AGENTS\.md`/);
  assert.match(latest, /  - 🔄 Run `bin\/rubocop`…/);

  await tracker.startStep("Running RuboCop & test suite", 15000);
  const afterStep = updates.at(-1);
  assert.match(afterStep, /- ✅ Running Gemini \(gemini-4-neon\) · 2 tools \(`13s`\)/);
  assert.equal(tracker.formatFinalTiming(21000), "_Completed in 20s · `gemini-4-neon` · 2 tool calls_");

  const events = [];
  const parser = createGeminiStreamParser({ onEvent: (ev) => events.push(ev) });
  parser.push('Warning: ignored\n{"type":"init"}\n{"type":"message","role":"assistant","content":"Hel');
  parser.push('lo","delta":true}\n{"type":"tool_use","tool_name":"read_file"}');
  parser.flush();
  assert.equal(events.length, 3);
  assert.equal(events[1].content, "Hello");
  assert.equal(events[2].tool_name, "read_file");
  assert.equal(formatToolActivity("read_file", { file_path: "/workspace/repo/AGENTS.md" }), "Read `AGENTS.md`");
});

test("buildRepoMap, inlined static prefix, and buildResumePrompt delta skills work end-to-end", () => {
  const repoRoot = path.resolve(process.cwd());
  const repoMap = buildRepoMap(repoRoot);
  assert.match(repoMap, /Repository Map \(Auto-Generated Snapshot\)/);
  assert.match(repoMap, /Next sketch number:/);
  assert.match(repoMap, /Next sequence number:/);
  assert.match(repoMap, /`lib\/studio\/` files:/);

  const fullPrompt = buildAgentPrompt({
    mode: "concept",
    issue: { number: 99, title: "Leek", user: { login: "jwenerd" }, body: "Kawaii leek" },
    comments: [],
    triggerBody: "Kawaii leek",
    repoDir: repoRoot
  });
  assert.match(fullPrompt, /ALREADY INLINED below/);
  assert.match(fullPrompt, /### Inlined Reference: `AGENTS\.md`/);
  assert.match(fullPrompt, /### Inlined Reference: `\.agents\/skills\/sketch-grill\/SKILL\.md`/);
  assert.match(fullPrompt, /### Inlined Reference: `\.agents\/skills\/studio-ideas\/SKILL\.md`/);
  assert.ok(fullPrompt.indexOf("Inlined Studio Context & Skills") < fullPrompt.indexOf("GitHub Thread Context"));

  // Resuming concept -> concept should NOT re-inline already-loaded skills or full transcript
  const samePhase = buildResumePrompt({
    mode: "concept",
    issue: { number: 99, title: "Leek" },
    triggerBody: "Make the eyes bigger",
    repoDir: repoRoot,
    loadedSkills: [".agents/skills/sketch-grill/SKILL.md", ".agents/skills/studio-ideas/SKILL.md"]
  });
  assert.deepEqual(samePhase.newlyLoadedSkills, []);
  assert.doesNotMatch(samePhase.prompt, /Inlined Reference:/);
  assert.match(samePhase.prompt, /Make the eyes bigger/);

  // Resuming concept -> build_sketch should inline ONLY the newly required build skills + refreshed repo map
  const buildPhase = buildResumePrompt({
    mode: "build_sketch",
    issue: { number: 99, title: "Leek" },
    triggerBody: "/build sketch",
    repoDir: repoRoot,
    loadedSkills: [".agents/skills/sketch-grill/SKILL.md", ".agents/skills/studio-ideas/SKILL.md"]
  });
  assert.deepEqual(buildPhase.newlyLoadedSkills, [
    ".agents/skills/asobi/SKILL.md",
    ".agents/skills/sketch-build/SKILL.md"
  ]);
  assert.match(buildPhase.prompt, /Newly Loaded Skills for This Phase/);
  assert.match(buildPhase.prompt, /### Inlined Reference: `\.agents\/skills\/asobi\/SKILL\.md`/);
  assert.match(buildPhase.prompt, /### Inlined Reference: `\.agents\/skills\/sketch-build\/SKILL\.md`/);
  assert.match(buildPhase.prompt, /Repository Map \(Auto-Generated Snapshot\)/);
});

test("resolveSessionKey and hasGeminiChatFiles unify Issue -> PR sessions", () => {
  assert.equal(resolveSessionKey({ issueNumber: 42 }), "issue-42");
  assert.equal(resolveSessionKey({ issueNumber: 55, prNumber: 55, prHeadRef: "agent/issue-42" }), "issue-42");
  assert.equal(resolveSessionKey({ issueNumber: 55, prNumber: 55, prHeadRef: "agent/bank-issue-42" }), "issue-42");
  assert.equal(resolveSessionKey({ issueNumber: 55, prNumber: 55, prHeadRef: "custom", prBody: "Closes #42\nDone" }), "issue-42");
  assert.equal(resolveSessionKey({ issueNumber: 55, prNumber: 55, prHeadRef: "custom", prBody: "No ref" }), "pr-55");

  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-sess-test-"));
  try {
    assert.equal(hasGeminiChatFiles(tmpDir), false);
    const chatsDir = path.join(tmpDir, "abc123", "chats");
    fs.mkdirSync(chatsDir, { recursive: true });
    assert.equal(hasGeminiChatFiles(tmpDir), false);
    fs.writeFileSync(path.join(chatsDir, "session-1.jsonl"), "{}\n");
    assert.equal(hasGeminiChatFiles(tmpDir), true);
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
});

test("buildAgentPrompt scopes rubocop to changed .rb files and skips rake test", () => {
  const issue = { number: 42, title: "Test", user: { login: "jwenerd" }, body: "Test body" };

  for (const mode of ["build_sketch", "build_sequence", "pr_iterate"]) {
    const prompt = buildAgentPrompt({
      mode,
      issue: mode === "pr_iterate" ? { ...issue, pull_request: {} } : issue
    });
    assert.match(prompt, /NEVER run `bundle exec rake test` in Cloud Run/);
    assert.match(prompt, /bin\/rubocop <changed \.rb files>/);
    assert.match(prompt, /skip `rake test`/);
  }
});

test("parsePorcelainFiles and detectPieceFromPaths parse git status and sketch/sequence paths", () => {
  const statusOut = [
    " M sketches/19-kawaii-blinking-leek/sketch.rb",
    "?? sketches/19-kawaii-blinking-leek/SPEC.md",
    "R  sketches/old.rb -> sketches/19-kawaii-blinking-leek/new.rb",
    ""
  ].join("\n");

  assert.deepEqual(parsePorcelainFiles(statusOut), [
    "sketches/19-kawaii-blinking-leek/sketch.rb",
    "sketches/19-kawaii-blinking-leek/SPEC.md",
    "sketches/19-kawaii-blinking-leek/new.rb"
  ]);

  assert.deepEqual(detectPieceFromPaths(["README.md", "sketches/19-leek/sketch.rb"]), {
    kind: "sketch",
    slug: "19-leek"
  });
  assert.deepEqual(detectPieceFromPaths(["sequences/03-lanterns/sequence.rb"]), {
    kind: "sequence",
    slug: "03-lanterns"
  });
  assert.equal(detectPieceFromPaths(["README.md", "ideas/README.md"]), null);
});

test("stripTrailingUxFooter, ensureUxFooter, and parseGeminiOutput handle edge cases", () => {
  const withFooter = "Great idea!\n\n---\n\n### What I did\n- Foo\n\n### Next steps / Options\n- Bar";
  assert.equal(stripTrailingUxFooter(withFooter), "Great idea!");
  assert.equal(ensureUxFooter(withFooter, { isConcept: true, issueNumber: 5 }), withFooter);

  const appended = ensureUxFooter("Short reply", { isConcept: true, issueNumber: 5 });
  assert.match(appended, /Short reply/);
  assert.match(appended, /### What I did/);
  assert.match(appended, /Issue #5/);
  assert.match(appended, /### Next steps \/ Options/);

  assert.equal(parseGeminiOutput('{"response":"Hello world"}'), "Hello world");
  assert.equal(parseGeminiOutput('Noise line\n{"response":"Recovered"}'), "Recovered");
  assert.equal(parseGeminiOutput("Plain text reply"), "Plain text reply");
  assert.equal(parseGeminiOutput(""), "");
});

test("runGeminiWithSession handles fresh turns, resume, fallback, /fresh reset, and failure isolation", async () => {
  const baseArgs = {
    sessionsBucket: "test-sessions",
    sessionKey: "issue-40",
    mode: "concept",
    issue: { number: 40, title: "Leek", user: { login: "jwenerd" }, body: "Blinking leek" },
    comments: [],
    triggerBody: "Blinking leek",
    repoDir: process.cwd(),
    model: "gemini-4-neon"
  };

  // 1. Fresh turn (no prior session)
  let uploadedMeta = null;
  const calls1 = [];
  const out1 = await runGeminiWithSession({
    ...baseArgs,
    deps: {
      downloadSession: async () => ({ resumedAvailable: false, meta: null, downloadedCount: 0 }),
      clearLocalGeminiSessions: () => {},
      invokeGemini: async (opts) => {
        calls1.push(opts.resume);
        return "Turn 1 reply";
      },
      uploadSession: async ({ meta }) => {
        uploadedMeta = meta;
        return { uploadedCount: 4 };
      }
    }
  });
  assert.equal(out1, "Turn 1 reply");
  assert.deepEqual(calls1, [false]);
  assert.equal(uploadedMeta.turnCount, 1);

  // 2. Resumed turn (prior session exists)
  let uploadedMeta2 = null;
  const calls2 = [];
  const out2 = await runGeminiWithSession({
    ...baseArgs,
    mode: "build_sketch",
    deps: {
      downloadSession: async () => ({
        resumedAvailable: true,
        meta: { loadedSkills: [".agents/skills/sketch-grill/SKILL.md"], turnCount: 2 },
        downloadedCount: 3
      }),
      clearLocalGeminiSessions: () => {},
      invokeGemini: async (opts) => {
        calls2.push(opts.resume);
        return "Resumed reply";
      },
      uploadSession: async ({ meta }) => {
        uploadedMeta2 = meta;
        return { uploadedCount: 4 };
      }
    }
  });
  assert.equal(out2, "Resumed reply");
  assert.deepEqual(calls2, [true]);
  assert.equal(uploadedMeta2.turnCount, 3);
  assert.ok(uploadedMeta2.loadedSkills.includes(".agents/skills/asobi/SKILL.md"));
  assert.ok(uploadedMeta2.loadedSkills.includes(".agents/skills/sketch-grill/SKILL.md"));

  // 3. Resume failure falls back to fresh session and resets turnCount to 1
  let clearedCount = 0;
  let uploadedMeta3 = null;
  const calls3 = [];
  const out3 = await runGeminiWithSession({
    ...baseArgs,
    deps: {
      downloadSession: async () => ({
        resumedAvailable: true,
        meta: { loadedSkills: [], turnCount: 4 },
        downloadedCount: 3
      }),
      clearLocalGeminiSessions: () => {
        clearedCount += 1;
      },
      invokeGemini: async (opts) => {
        calls3.push(opts.resume);
        if (opts.resume) throw new Error("corrupt session");
        return "Fallback reply";
      },
      uploadSession: async ({ meta }) => {
        uploadedMeta3 = meta;
        return { uploadedCount: 4 };
      }
    }
  });
  assert.equal(out3, "Fallback reply");
  assert.deepEqual(calls3, [true, false]);
  assert.equal(clearedCount, 1);
  assert.equal(uploadedMeta3.turnCount, 1);

  // 4. /fresh (resetSession: true) skips download and clears local sessions
  let downloadCalled = false;
  let clearedFresh = 0;
  await runGeminiWithSession({
    ...baseArgs,
    resetSession: true,
    deps: {
      downloadSession: async () => {
        downloadCalled = true;
        return { resumedAvailable: true, meta: null, downloadedCount: 0 };
      },
      clearLocalGeminiSessions: () => {
        clearedFresh += 1;
      },
      invokeGemini: async () => "Fresh reply",
      uploadSession: async () => ({ uploadedCount: 4 })
    }
  });
  assert.equal(downloadCalled, false);
  assert.equal(clearedFresh, 1);

  // 5. Gemini failure does NOT upload session to GCS
  let uploadCalledOnErr = false;
  await assert.rejects(
    () => runGeminiWithSession({
      ...baseArgs,
      deps: {
        downloadSession: async () => ({ resumedAvailable: false, meta: null, downloadedCount: 0 }),
        clearLocalGeminiSessions: () => {},
        invokeGemini: async () => {
          throw new Error("boom");
        },
        uploadSession: async () => {
          uploadCalledOnErr = true;
          return { uploadedCount: 0 };
        }
      }
    }),
    /boom/
  );
  assert.equal(uploadCalledOnErr, false);
});
