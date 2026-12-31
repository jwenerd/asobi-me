import assert from "node:assert/strict";
import { EventEmitter } from "node:events";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import test from "node:test";

import { parseSlashCommands, resolveModel } from "../src/commands.mjs";
import { contentTypeFor, downloadDirectory, publicGcsUrl, updateJsonAtomic, uploadDirectory } from "../src/gcs.mjs";
import {
  extractGeminiStats,
  extractStatusTags,
  invokeGemini,
  parseGeminiOutput,
  runGeminiWithSession,
  stripStatusTags
} from "../src/gemini.mjs";
import { detectPieceFromPaths, parsePorcelainFiles, runCmdResult } from "../src/git.mjs";
import { downloadAttachments, extractAttachmentUrls } from "../src/images.mjs";
import { resolveBankPrTitle } from "../src/lanes/bank.mjs";
import {
  buildInitialPrBody,
  extractRubocopSummary,
  publishBuildOutcome,
  readMarkdownH1,
  resolveBuildPrTitle,
  runRubocopAutoFormat
} from "../src/lanes/build.mjs";
import {
  buildAgentPrompt,
  buildRepoMap,
  buildResumePrompt,
  cleanHistoricalCommentBody,
  ensureUxFooter,
  formatThreadTranscript,
  formatTurnFooter,
  parseTargetFormat,
  resolveSkillPaths,
  stripTrailingUxFooter
} from "../src/prompts.mjs";
import { parseSvgDimensions } from "../src/rasterize_png.mjs";
import {
  buildRenderMetadata,
  metaObjectPath,
  metaPathForMp4Path,
  mp4ObjectPath,
  parseRenderLoopsArgs,
  partitionTargets,
  runRenderLoops,
  shardTargets
} from "../src/render_loops.mjs";
import { paramsFromEnv, parseCliArgs } from "../src/run_agent.mjs";
import { createWorkerServer } from "../src/server.mjs";
import { hasGeminiChatFiles, resolveSessionKey } from "../src/sessions.mjs";
import {
  buildCloudRunLogUrl,
  createGeminiStreamParser,
  formatDuration,
  formatToolActivity,
  inferToolHint,
  StatusTracker
} from "../src/status.mjs";

test("resolveModel selects Helium defaults, NEON_MODEL on /neon, FAST_MODEL on /fast, and explicit overrides", () => {
  const env = {
    CONCEPT_MODEL: "gemini-4-helium",
    BUILD_MODEL: "gemini-4-helium",
    NEON_MODEL: "gemini-4-neon",
    FAST_MODEL: "gemini-4-hydrogen"
  };

  assert.equal(resolveModel({ jobType: "concept", modelOverride: "", env }), "gemini-4-helium");
  assert.equal(resolveModel({ jobType: "build", modelOverride: "", env }), "gemini-4-helium");
  assert.equal(resolveModel({ jobType: "concept", modelOverride: "neon", env }), "gemini-4-neon");
  assert.equal(resolveModel({ jobType: "build", modelOverride: "neon", env }), "gemini-4-neon");
  assert.equal(resolveModel({ jobType: "concept", modelOverride: "fast", env }), "gemini-4-hydrogen");
  assert.equal(resolveModel({ jobType: "build", modelOverride: "gemini-custom", env }), "gemini-custom");

  // Built-in fallbacks when env vars are unset
  assert.equal(resolveModel({ jobType: "concept", modelOverride: "", env: {} }), "gemini-4-helium");
  assert.equal(resolveModel({ jobType: "build", modelOverride: "", env: {} }), "gemini-4-helium");
  assert.equal(resolveModel({ jobType: "build", modelOverride: "neon", env: {} }), "gemini-4-neon");
  assert.equal(resolveModel({ jobType: "concept", modelOverride: "fast", env: {} }), "gemini-4-hydrogen");
});

test("parseSlashCommands handles /build, /bank, /neon, /fast, /fresh, and /preview", () => {
  const res = parseSlashCommands("/fast\n/fresh\n/build sketch\nKeep strokes crisp");
  assert.equal(res.modelOverride, "fast");
  assert.equal(res.resetSession, true);
  assert.equal(res.command, "build");
  assert.equal(res.buildTarget, "sketch");
  assert.equal(res.promptText, "Keep strokes crisp");

  const neonRes = parseSlashCommands("/neon\n/build sequence\nGo deeper");
  assert.equal(neonRes.modelOverride, "neon");
  assert.equal(neonRes.command, "build");
  assert.equal(neonRes.buildTarget, "sequence");
  assert.equal(neonRes.promptText, "Go deeper");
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
    const fakeFetch = async () =>
      new Response(Buffer.from([137, 80, 78, 71]), {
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
  assert.deepEqual(resolveSkillPaths({ mode: "pr_iterate", existingBranchFiles: ["sketches/19-leek/sketch.rb"] }), [
    ".agents/skills/sketch-build/SKILL.md",
    ".agents/skills/asobi/SKILL.md"
  ]);
  assert.deepEqual(resolveSkillPaths({ mode: "pr_iterate", existingBranchFiles: ["sequences/04-test/sequence.rb"] }), [
    ".agents/skills/sequence-build/SKILL.md",
    ".agents/skills/studio-sequences/SKILL.md"
  ]);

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
  assert.equal(formatToolActivity("read_file", { file_path: "/workspace/repo/Gemfile" }), "Read `Gemfile`");
  assert.equal(
    formatToolActivity("write_file", { file_path: "sketches/18-saguaro/sketch.rb" }),
    "Write `sketches/18-saguaro/sketch.rb`"
  );
  assert.equal(formatToolActivity("replace", { file_path: "SPEC.md" }), "Edit `SPEC.md`");
  assert.equal(
    formatToolActivity("run_shell_command", { command: "bundle exec bin/rubocop" }),
    "Run `bundle exec bin/rubocop`"
  );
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
  assert.match(latest, / {2}- ✅ Read `AGENTS\.md`/);
  assert.match(latest, / {2}- 🔄 Run `bin\/rubocop`…/);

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
  assert.match(repoMap, /`assets\/fonts\/` files:/);
  assert.match(repoMap, /Fredoka-SemiBold\.ttf/);

  const fullPrompt = buildAgentPrompt({
    mode: "concept",
    issue: { number: 99, title: "Leek", user: { login: "jwenerd" }, body: "Kawaii leek" },
    comments: [],
    triggerBody: "Kawaii leek",
    repoDir: repoRoot
  });
  assert.match(fullPrompt, /ALREADY INLINED below/);
  assert.match(fullPrompt, /### Inlined Reference: `AGENTS\.md`/);
  assert.match(fullPrompt, /### Inlined Reference: `\.agents\/skills\/_shared\/surfaces-and-effects\.md`/);
  assert.match(fullPrompt, /### Inlined Reference: `\.agents\/skills\/sketch-grill\/SKILL\.md`/);
  assert.doesNotMatch(fullPrompt, /### Inlined Reference: `\.agents\/skills\/studio-ideas\/SKILL\.md`/);
  assert.doesNotMatch(fullPrompt, /## Latest Trigger Message/);
  assert.ok(fullPrompt.indexOf("Inlined Studio Context") < fullPrompt.indexOf("Skills:"));
  assert.ok(
    fullPrompt.indexOf("### Inlined Reference: `.agents/skills/_shared/surfaces-and-effects.md`") >
      fullPrompt.indexOf("## Inlined Studio Context")
  );
  assert.ok(
    fullPrompt.indexOf("### Inlined Reference: `.agents/skills/_shared/surfaces-and-effects.md`") <
      fullPrompt.indexOf("Skills:")
  );
  assert.ok(fullPrompt.indexOf("Skills:") < fullPrompt.indexOf("Inlined Lane Skills"));
  assert.ok(fullPrompt.indexOf("Inlined Lane Skills") < fullPrompt.indexOf("GitHub Thread Context"));

  // Resuming concept -> concept should NOT re-inline already-loaded skills, task instructions, or full transcript
  const samePhase = buildResumePrompt({
    mode: "concept",
    issue: { number: 99, title: "Leek" },
    triggerBody: "Make the eyes bigger",
    repoDir: repoRoot,
    loadedSkills: [".agents/skills/sketch-grill/SKILL.md"],
    lastMode: "concept"
  });
  assert.deepEqual(samePhase.newlyLoadedSkills, []);
  assert.doesNotMatch(samePhase.prompt, /Inlined Reference:/);
  assert.doesNotMatch(samePhase.prompt, /## Task:/);
  assert.doesNotMatch(samePhase.prompt, /Repository Map/);
  assert.match(samePhase.prompt, /Make the eyes bigger/);

  // Resuming concept -> build_sketch should inline ONLY the newly required build skills + task instructions + refreshed repo map
  const buildPhase = buildResumePrompt({
    mode: "build_sketch",
    issue: { number: 99, title: "Leek" },
    triggerBody: "/build sketch",
    repoDir: repoRoot,
    loadedSkills: [".agents/skills/sketch-grill/SKILL.md"],
    lastMode: "concept"
  });
  assert.deepEqual(buildPhase.newlyLoadedSkills, [
    ".agents/skills/asobi/SKILL.md",
    ".agents/skills/sketch-build/SKILL.md"
  ]);
  assert.match(buildPhase.prompt, /## Task: Build Sketch from Thread/);
  assert.match(buildPhase.prompt, /Newly Loaded Skills for This Phase/);
  assert.match(buildPhase.prompt, /### Inlined Reference: `\.agents\/skills\/asobi\/SKILL\.md`/);
  assert.match(buildPhase.prompt, /### Inlined Reference: `\.agents\/skills\/sketch-build\/SKILL\.md`/);
  assert.match(buildPhase.prompt, /Repository Map \(Auto-Generated Snapshot\)/);
  assert.ok(
    buildPhase.prompt.indexOf("Newly Loaded Skills for This Phase") <
      buildPhase.prompt.indexOf("## Task: Build Sketch from Thread")
  );

  // Resuming pr_iterate -> pr_iterate skips repoMap and repeated task instructions
  const prSameMode = buildResumePrompt({
    mode: "pr_iterate",
    issue: { number: 99, title: "Leek", pull_request: {} },
    triggerBody: "Slow down the bounce",
    existingBranchFiles: ["sketches/19-leek/sketch.rb"],
    repoDir: repoRoot,
    loadedSkills: [
      ".agents/skills/sketch-grill/SKILL.md",
      ".agents/skills/asobi/SKILL.md",
      ".agents/skills/sketch-build/SKILL.md"
    ],
    lastMode: "pr_iterate"
  });
  assert.deepEqual(prSameMode.newlyLoadedSkills, []);
  assert.doesNotMatch(prSameMode.prompt, /Repository Map/);
  assert.doesNotMatch(prSameMode.prompt, /## Task:/);
  assert.match(prSameMode.prompt, /Slow down the bounce/);

  // Transitioning build_sketch -> pr_iterate includes task instructions once, still omits repoMap
  const prTransition = buildResumePrompt({
    mode: "pr_iterate",
    issue: { number: 99, title: "Leek", pull_request: {} },
    triggerBody: "Slow down the bounce",
    existingBranchFiles: ["sketches/19-leek/sketch.rb"],
    repoDir: repoRoot,
    loadedSkills: [".agents/skills/asobi/SKILL.md", ".agents/skills/sketch-build/SKILL.md"],
    lastMode: "build_sketch"
  });
  assert.match(prTransition.prompt, /## Task: Iterate on Existing Sketch or Sequence PR/);
  assert.doesNotMatch(prTransition.prompt, /Repository Map/);
});

test("resolveSkillPaths keeps loaded grill skill mid-thread and narrows ideas/ PRs", () => {
  assert.deepEqual(resolveSkillPaths({ mode: "concept", issue: { title: "Leek" }, triggerBody: "A bouncing leek" }), [
    ".agents/skills/sketch-grill/SKILL.md"
  ]);
  assert.deepEqual(
    resolveSkillPaths({
      mode: "concept",
      issue: { title: "Leek" },
      triggerBody: "Keep it a sketch, not a sequence",
      loadedSkills: [".agents/skills/sketch-grill/SKILL.md"]
    }),
    [".agents/skills/sketch-grill/SKILL.md"]
  );
  assert.deepEqual(
    resolveSkillPaths({
      mode: "concept",
      issue: { title: "Dawn Lanterns" },
      triggerBody: "Multi-scene sequence of lanterns"
    }),
    [".agents/skills/sequence-grill/SKILL.md"]
  );
  assert.deepEqual(
    resolveSkillPaths({
      mode: "pr_iterate",
      existingBranchFiles: ["ideas/concepts/lanterns.md", "ideas/README.md"]
    }),
    [".agents/skills/studio-ideas/SKILL.md"]
  );
  assert.equal(
    parseTargetFormat("### Idea / Mood\nAloe\n\n### Target Format\n<!-- sketch | sequence | undecided -->\nsketch"),
    "sketch"
  );
  assert.equal(parseTargetFormat("### Target Format\n<!-- sketch | sequence | undecided -->\nsequence"), "sequence");
  assert.equal(parseTargetFormat("### Target Format\n<!-- sketch | sequence | undecided -->\nundecided"), null);
  assert.deepEqual(
    resolveSkillPaths({
      mode: "concept",
      issue: {
        title: "[Concept]",
        body: "### Idea / Mood\nAloe\n\n### Target Format\n<!-- sketch | sequence | undecided -->\nsketch"
      }
    }),
    [".agents/skills/sketch-grill/SKILL.md"]
  );
  assert.deepEqual(
    resolveSkillPaths({
      mode: "build",
      issue: { body: "### Target Format\n<!-- sketch | sequence | undecided -->\nsketch" }
    }),
    [".agents/skills/sketch-build/SKILL.md", ".agents/skills/asobi/SKILL.md"]
  );
  assert.deepEqual(
    resolveSkillPaths({
      mode: "build",
      issue: { body: "### Target Format\n<!-- sketch | sequence | undecided -->\nsequence" }
    }),
    [".agents/skills/sequence-build/SKILL.md", ".agents/skills/studio-sequences/SKILL.md"]
  );
  assert.deepEqual(
    resolveSkillPaths({
      mode: "build",
      issue: { body: "### Target Format\n<!-- sketch | sequence | undecided -->\nundecided" }
    }),
    [
      ".agents/skills/sketch-build/SKILL.md",
      ".agents/skills/asobi/SKILL.md",
      ".agents/skills/sequence-build/SKILL.md",
      ".agents/skills/studio-sequences/SKILL.md"
    ]
  );
});

test("formatThreadTranscript & buildAgentPrompt filter status/trigger comments and clean bot footers", () => {
  const issue = { number: 77, title: "Koi", user: { login: "jwenerd" }, body: "Initial koi idea" };
  const comments = [
    {
      id: 101,
      user: { login: "asobi-agent[bot]", type: "Bot" },
      created_at: "2026-12-07T01:00:00Z",
      body: "Here is a crisp direction.\n\n![Preview Thumbnail](https://example.com/thumb.png)\n\n### What I did\n- Brainstormed.\n\n### Next steps / Options\n- Reply.\n\n_Completed in 12s · `gemini-4-neon` · 1 tool call_"
    },
    {
      id: 102,
      user: { login: "asobi-agent[bot]", type: "Bot" },
      created_at: "2026-12-07T01:01:00Z",
      body: "👀 **Working on it** — `concept`"
    },
    {
      id: 103,
      user: { login: "jwenerd", type: "User" },
      created_at: "2026-12-07T01:02:00Z",
      body: "Make the water indigo."
    }
  ];

  assert.equal(cleanHistoricalCommentBody(comments[0]), "Here is a crisp direction.");

  const transcript = formatThreadTranscript(issue, comments, { excludeCommentIds: [103] });
  assert.match(transcript, /Here is a crisp direction\./);
  assert.doesNotMatch(transcript, /### What I did/);
  assert.doesNotMatch(transcript, /_Completed in/);
  assert.doesNotMatch(transcript, /Preview Thumbnail/);
  assert.doesNotMatch(transcript, /Working on it/);
  assert.doesNotMatch(transcript, /Make the water indigo/);

  const prompt = buildAgentPrompt({
    mode: "concept",
    issue,
    comments,
    triggerBody: "Make the water indigo.",
    triggerCommentId: 103,
    statusCommentId: 102
  });
  assert.match(prompt, /## Latest Trigger Message\nMake the water indigo\./);
  const threadSection = prompt.slice(
    prompt.indexOf("## GitHub Thread Context"),
    prompt.indexOf("## Latest Trigger Message")
  );
  assert.doesNotMatch(threadSection, /Make the water indigo\./);
  assert.doesNotMatch(threadSection, /Working on it/);
});

test("extractGeminiStats normalizes snake_case and camelCase stats payloads", () => {
  assert.equal(extractGeminiStats(null), null);
  assert.equal(extractGeminiStats({}), null);
  assert.deepEqual(
    extractGeminiStats({
      input_tokens: 1200,
      cached: 900,
      output_tokens: 150,
      total_tokens: 1350,
      duration_ms: 4200
    }),
    {
      inputTokens: 1200,
      cachedTokens: 900,
      outputTokens: 150,
      totalTokens: 1350,
      durationMs: 4200
    }
  );
  assert.deepEqual(
    extractGeminiStats({
      inputTokens: 800,
      cachedTokens: 600,
      outputTokens: 80
    }),
    {
      inputTokens: 800,
      cachedTokens: 600,
      outputTokens: 80
    }
  );
});

test("resolveSessionKey and hasGeminiChatFiles unify Issue -> PR sessions", () => {
  assert.equal(resolveSessionKey({ issueNumber: 42 }), "issue-42");
  assert.equal(resolveSessionKey({ issueNumber: 55, prNumber: 55, prHeadRef: "agent/issue-42" }), "issue-42");
  assert.equal(resolveSessionKey({ issueNumber: 55, prNumber: 55, prHeadRef: "agent/bank-issue-42" }), "issue-42");
  assert.equal(
    resolveSessionKey({ issueNumber: 55, prNumber: 55, prHeadRef: "custom", prBody: "Closes #42\nDone" }),
    "issue-42"
  );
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

test("buildAgentPrompt forbids rubocop and rake test in Cloud Run", () => {
  const issue = { number: 42, title: "Test", user: { login: "jwenerd" }, body: "Test body" };

  for (const mode of ["build", "build_sketch", "build_sequence", "pr_iterate"]) {
    const prompt = buildAgentPrompt({
      mode,
      issue: mode === "pr_iterate" ? { ...issue, pull_request: {} } : issue
    });
    assert.match(
      prompt,
      /NEVER run `bin\/rubocop`, `rubocop`, `rake format`, `rake lint`, or `bundle exec rake test` in Cloud Run/
    );
    assert.match(prompt, /skip `bin\/rubocop` and `rake test`/);
    assert.doesNotMatch(prompt, /Run `bin\/rubocop/);
  }
});

test("concept and bare /build prompts avoid dual /build options when format is known and auto-detect in build mode", () => {
  const repoRoot = path.resolve(process.cwd());
  const knownSketchPrompt = buildAgentPrompt({
    mode: "concept",
    issue: {
      number: 95,
      title: "[Concept]",
      user: { login: "jwenerd" },
      body: "### Idea / Mood\nMouse & aloe\n\n### Target Format\n<!-- sketch | sequence | undecided -->\nsketch"
    },
    repoDir: repoRoot
  });
  assert.match(knownSketchPrompt, /do NOT list separate `\/build sketch` and `\/build sequence` commands/);
  assert.match(knownSketchPrompt, /`\/neon`/);
  assert.match(knownSketchPrompt, /use the faster model/);

  const undecidedPrompt = buildAgentPrompt({
    mode: "concept",
    issue: {
      number: 96,
      title: "[Concept]",
      user: { login: "jwenerd" },
      body: "### Idea / Mood\nMouse & aloe\n\n### Target Format\n<!-- sketch | sequence | undecided -->\nundecided"
    },
    repoDir: repoRoot
  });
  assert.match(
    undecidedPrompt,
    /only mention `\/build sketch` or `\/build sequence` if the target format is still undecided/
  );

  const bareBuildResume = buildResumePrompt({
    mode: "build",
    issue: {
      number: 95,
      title: "[Concept]",
      body: "### Target Format\n<!-- sketch | sequence | undecided -->\nsequence"
    },
    triggerBody: "/build",
    repoDir: repoRoot,
    loadedSkills: [".agents/skills/sketch-grill/SKILL.md"],
    lastMode: "concept"
  });
  assert.match(bareBuildResume.prompt, /## Task: Build Sketch or Studio::Sequence from Thread/);
  assert.match(bareBuildResume.prompt, /honoring any mid-thread format pivot/);
  assert.match(bareBuildResume.prompt, /Repository Map \(Auto-Generated Snapshot\)/);
});

test("runRubocopAutoFormat auto-formats cleanly, tolerates exit 1 warnings, and throws on fatal exit 2", async () => {
  assert.equal(
    extractRubocopSummary("Inspecting 1 file\nC\n\n1 file inspected, 2 offenses detected, 1 offense corrected\n"),
    "1 file inspected, 2 offenses detected, 1 offense corrected"
  );
  assert.equal(extractRubocopSummary("no summary here"), "");

  // Empty file list is a no-op
  const emptyRes = await runRubocopAutoFormat({
    files: [],
    cwd: "/tmp",
    runResultImpl: async () => {
      throw new Error("should not run");
    }
  });
  assert.deepEqual(emptyRes, { files: [], exitCode: 0, remainingOffenses: false, summary: "" });

  // Exit 0: clean auto-format, calls `bundle exec rubocop -a --force-exclusion`
  let capturedCmd = null;
  const cleanRes = await runRubocopAutoFormat({
    files: ["sketches/27-demo/sketch.rb"],
    cwd: "/tmp/repo",
    runResultImpl: async (cmd, args, opts) => {
      capturedCmd = { cmd, args, opts };
      return {
        code: 0,
        stdout: "Inspecting 1 file\n.\n\n1 file inspected, no offenses detected\n",
        stderr: ""
      };
    }
  });
  assert.deepEqual(capturedCmd, {
    cmd: "bundle",
    args: ["exec", "rubocop", "-a", "--force-exclusion", "sketches/27-demo/sketch.rb"],
    opts: { cwd: "/tmp/repo" }
  });
  assert.equal(cleanRes.exitCode, 0);
  assert.equal(cleanRes.remainingOffenses, false);
  assert.equal(cleanRes.summary, "1 file inspected, no offenses detected");

  // Exit 1: auto-fixes applied, remaining uncorrectable offenses are warned (not fatal)
  const warnings = [];
  const warnRes = await runRubocopAutoFormat({
    files: ["sketches/27-demo/sketch.rb"],
    cwd: "/tmp/repo",
    warn: (msg) => warnings.push(msg),
    runResultImpl: async () => ({
      code: 1,
      stdout:
        "sketches/27-demo/sketch.rb:12:121: C: Layout/LineLength\n1 file inspected, 2 offenses detected, 1 offense corrected\n",
      stderr: ""
    })
  });
  assert.equal(warnRes.exitCode, 1);
  assert.equal(warnRes.remainingOffenses, true);
  assert.equal(warnRes.summary, "1 file inspected, 2 offenses detected, 1 offense corrected");
  assert.equal(warnings.length, 1);
  assert.match(warnings[0], /Layout\/LineLength/);

  // Exit 2: fatal RuboCop error still rejects
  await assert.rejects(
    () =>
      runRubocopAutoFormat({
        files: ["sketches/27-demo/sketch.rb"],
        cwd: "/tmp/repo",
        runResultImpl: async () => ({
          code: 2,
          stdout: "",
          stderr: "Error: invalid .rubocop.yml"
        })
      }),
    /failed \(2\):[\s\S]*invalid \.rubocop\.yml/
  );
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
  assert.equal(ensureUxFooter(withFooter, { issueNumber: 5 }), withFooter);

  const appended = ensureUxFooter("Short reply", { issueNumber: 5, targetFormat: "sketch" });
  assert.match(appended, /Short reply/);
  assert.match(appended, /### What I did/);
  assert.match(appended, /Issue #5/);
  assert.match(appended, /### Next steps \/ Options/);
  assert.match(appended, /Comment `\/build` to build this sketch/);
  assert.doesNotMatch(appended, /\/build sketch/);
  assert.doesNotMatch(appended, /\/build sequence/);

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

  // 2. Resumed turn (prior session exists) — should NOT call loadComments(), and omits repeated task instructions when lastMode matches
  let uploadedMeta2 = null;
  let loadCommentsCalledOnResume = false;
  const calls2 = [];
  const out2 = await runGeminiWithSession({
    ...baseArgs,
    mode: "build_sketch",
    loadComments: async () => {
      loadCommentsCalledOnResume = true;
      return [];
    },
    deps: {
      downloadSession: async () => ({
        resumedAvailable: true,
        meta: { loadedSkills: [".agents/skills/sketch-grill/SKILL.md"], turnCount: 2, lastMode: "concept" },
        downloadedCount: 3
      }),
      clearLocalGeminiSessions: () => {},
      invokeGemini: async (opts) => {
        calls2.push(opts.resume);
        assert.match(opts.prompt, /## Task: Build Sketch from Thread/);
        opts.onStats?.({ inputTokens: 1500, cachedTokens: 1100, outputTokens: 200 });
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
  assert.equal(loadCommentsCalledOnResume, false);
  assert.equal(uploadedMeta2.turnCount, 3);
  assert.ok(uploadedMeta2.loadedSkills.includes(".agents/skills/asobi/SKILL.md"));
  assert.ok(uploadedMeta2.loadedSkills.includes(".agents/skills/sketch-grill/SKILL.md"));

  // 2b. Resumed same-mode turn omits repeated task instructions
  await runGeminiWithSession({
    ...baseArgs,
    mode: "concept",
    triggerBody: "Use cobalt blue",
    deps: {
      downloadSession: async () => ({
        resumedAvailable: true,
        meta: { loadedSkills: [".agents/skills/sketch-grill/SKILL.md"], turnCount: 1, lastMode: "concept" },
        downloadedCount: 3
      }),
      clearLocalGeminiSessions: () => {},
      invokeGemini: async (opts) => {
        assert.equal(opts.resume, true);
        assert.doesNotMatch(opts.prompt, /## Task:/);
        return "Same mode reply";
      },
      uploadSession: async () => ({ uploadedCount: 4 })
    }
  });

  // 3. Resume failure falls back to fresh session, loads comments lazily, filters status/trigger comments, and resets turnCount to 1
  let clearedCount = 0;
  let loadCommentsCalledOnFallback = false;
  let uploadedMeta3 = null;
  const calls3 = [];
  const out3 = await runGeminiWithSession({
    ...baseArgs,
    triggerCommentId: 501,
    statusCommentId: 502,
    loadComments: async () => {
      loadCommentsCalledOnFallback = true;
      return [
        { id: 1, user: { login: "jwenerd" }, body: "Prior comment" },
        { id: 501, user: { login: "jwenerd" }, body: "Blinking leek" },
        { id: 502, user: { login: "asobi-agent[bot]", type: "Bot" }, body: "👀 **Working on it**" }
      ];
    },
    deps: {
      downloadSession: async () => ({
        resumedAvailable: true,
        meta: { loadedSkills: [], turnCount: 4, lastMode: "concept" },
        downloadedCount: 3
      }),
      clearLocalGeminiSessions: () => {
        clearedCount += 1;
      },
      invokeGemini: async (opts) => {
        calls3.push(opts.resume);
        if (opts.resume) throw new Error("corrupt session");
        assert.match(opts.prompt, /Prior comment/);
        assert.doesNotMatch(opts.prompt, /Working on it/);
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
  assert.equal(loadCommentsCalledOnFallback, true);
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
    () =>
      runGeminiWithSession({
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

test("partitionTargets respects content-addressed cache hits and missing GCS objects", async () => {
  const targets = [
    { kind: "sketch", slug: "01-cached", key: "sketch/01-cached", digest: "aaaa1111" },
    { kind: "sketch", slug: "02-skipped", key: "sketch/02-skipped", digest: "bbbb2222" },
    { kind: "sketch", slug: "03-changed", key: "sketch/03-changed", digest: "cccc3333" },
    { kind: "sequence", slug: "01-missing-obj", key: "sequence/01-missing-obj", digest: "dddd4444" }
  ];
  const manifest = {
    version: 1,
    items: {
      "sketch/01-cached": { status: "ready", digest: "aaaa1111", object_path: "mp4/sketch/01-cached/aaaa1111.mp4" },
      "sketch/02-skipped": { status: "skipped", reason: "interactive", digest: "bbbb2222" },
      "sketch/03-changed": { status: "ready", digest: "old00000", object_path: "mp4/sketch/03-changed/old00000.mp4" },
      "sequence/01-missing-obj": {
        status: "ready",
        digest: "dddd4444",
        object_path: "mp4/sequence/01-missing-obj/dddd4444.mp4"
      }
    }
  };

  const { cached, toRender } = await partitionTargets({
    targets,
    manifest,
    forceRender: false,
    checkObjectExists: async (objPath) => objPath === "mp4/sketch/01-cached/aaaa1111.mp4"
  });

  assert.deepEqual(
    cached.map((t) => t.key),
    ["sketch/01-cached", "sketch/02-skipped"]
  );
  assert.deepEqual(
    toRender.map((t) => t.key),
    ["sketch/03-changed", "sequence/01-missing-obj"]
  );
});

test("runRenderLoops caches hits, updates manifest incrementally, deletes superseded MP4s, and prunes deleted slugs", async () => {
  const tmpRepo = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-render-worker-test-"));
  const objects = new Map();
  const deletedPaths = [];
  const manifestWrites = [];

  try {
    const cachedObj = mp4ObjectPath({ kind: "sketch", slug: "01-cached", digest: "dig1" });
    const oldChangedObj = mp4ObjectPath({ kind: "sketch", slug: "02-updated", digest: "old2" });
    const staleObj = mp4ObjectPath({ kind: "sketch", slug: "99-deleted", digest: "old99" });

    objects.set(cachedObj, Buffer.from("cached-mp4"));
    objects.set(oldChangedObj, Buffer.from("old-mp4"));
    objects.set(staleObj, Buffer.from("stale-mp4"));

    const initialManifest = {
      version: 1,
      updated_at: "2026-12-01T00:00:00Z",
      items: {
        "sketch/01-cached": {
          status: "ready",
          kind: "sketch",
          slug: "01-cached",
          digest: "dig1",
          object_path: cachedObj
        },
        "sketch/02-updated": {
          status: "ready",
          kind: "sketch",
          slug: "02-updated",
          digest: "old2",
          object_path: oldChangedObj
        },
        "sketch/99-deleted": {
          status: "ready",
          kind: "sketch",
          slug: "99-deleted",
          digest: "old99",
          object_path: staleObj
        }
      }
    };

    const targetList = [
      { kind: "sketch", slug: "01-cached", key: "sketch/01-cached", digest: "dig1" },
      { kind: "sketch", slug: "02-updated", key: "sketch/02-updated", digest: "new2" },
      { kind: "sketch", slug: "03-interactive", key: "sketch/03-interactive", digest: "dig3" }
    ];

    const renderedKeys = [];
    const mockRun = async (_cmd, args) => {
      if (args.includes("--list-json")) {
        return JSON.stringify(targetList);
      }
      const targetKey = args[args.indexOf("--render") + 1];
      const outPath = args[args.indexOf("--out") + 1];
      renderedKeys.push(targetKey);

      if (targetKey === "sketch/03-interactive") {
        return JSON.stringify({
          status: "skipped",
          reason: "interactive",
          kind: "sketch",
          slug: "03-interactive",
          key: targetKey,
          digest: "dig3"
        });
      }

      fs.mkdirSync(path.dirname(outPath), { recursive: true });
      fs.writeFileSync(outPath, Buffer.from("fake-mp4-bytes"));
      return JSON.stringify({
        status: "rendered",
        kind: "sketch",
        slug: "02-updated",
        key: targetKey,
        digest: "new2",
        width: 1080,
        height: 1920,
        fps: 30,
        frame_count: 120,
        duration: 8.0,
        loops: 2,
        crf: 18,
        preset: "medium",
        size_bytes: 14
      });
    };

    let currentManifest = structuredClone(initialManifest);
    const mockGcs = {
      downloadJsonIfExists: async () => structuredClone(currentManifest),
      objectExists: async ({ objectPath }) => objects.has(objectPath),
      uploadFile: async ({ bucketName, localPath, objectPath }) => {
        objects.set(objectPath, fs.readFileSync(localPath));
        return `https://storage.googleapis.com/${bucketName}/${objectPath}`;
      },
      uploadJson: async ({ objectPath, data }) => {
        if (objectPath && objectPath !== "manifest.json") {
          objects.set(objectPath, Buffer.from(JSON.stringify(data)));
          return `https://storage.googleapis.com/test-media-bucket/${objectPath}`;
        }
        currentManifest = structuredClone(data);
        manifestWrites.push(structuredClone(data));
      },
      deleteObjectIfExists: async ({ objectPath }) => {
        deletedPaths.push(objectPath);
        objects.delete(objectPath);
        return true;
      }
    };

    const summary = await runRenderLoops({
      env: { MEDIA_BUCKET: "test-media-bucket", CONCURRENCY: "1" },
      localRepoDir: tmpRepo,
      run: mockRun,
      storageFactory: () => ({}),
      gcs: mockGcs,
      log: () => {}
    });

    assert.equal(summary.cachedCount, 1);
    assert.equal(summary.renderedCount, 1);
    assert.equal(summary.skippedCount, 1);
    assert.equal(summary.prunedCount, 1);
    assert.deepEqual(renderedKeys, ["sketch/02-updated", "sketch/03-interactive"]);
    const newMp4Obj = mp4ObjectPath({ kind: "sketch", slug: "02-updated", digest: "new2" });
    const newMetaObj = metaObjectPath({ kind: "sketch", slug: "02-updated", digest: "new2" });
    assert.ok(objects.has(newMp4Obj));
    assert.ok(objects.has(newMetaObj));
    const sidecar = JSON.parse(objects.get(newMetaObj).toString("utf8"));
    assert.equal(sidecar.kind, "sketch");
    assert.equal(sidecar.slug, "02-updated");
    assert.equal(sidecar.digest, "new2");
    assert.equal(sidecar.object_path, newMp4Obj);
    assert.equal(sidecar.frame_count, 120);
    assert.equal(sidecar.crf, 18);
    assert.equal(sidecar.preset, "medium");
    assert.equal(typeof sidecar.render_seconds, "number");
    assert.equal(sidecar.worker, undefined);

    assert.ok(deletedPaths.includes(oldChangedObj));
    assert.ok(deletedPaths.includes(metaPathForMp4Path(oldChangedObj)));
    assert.ok(deletedPaths.includes(staleObj));
    assert.ok(deletedPaths.includes(metaPathForMp4Path(staleObj)));
    assert.equal(currentManifest.items["sketch/99-deleted"], undefined);
    assert.equal(currentManifest.items["sketch/02-updated"].status, "ready");
    assert.equal(currentManifest.items["sketch/02-updated"].meta_object_path, newMetaObj);
    assert.equal(typeof currentManifest.items["sketch/02-updated"].render_seconds, "number");
    assert.equal(currentManifest.items["sketch/03-interactive"].status, "skipped");
    assert.ok(manifestWrites.length >= 2);
  } finally {
    fs.rmSync(tmpRepo, { recursive: true, force: true });
  }
});

test("shardTargets and runRenderLoops shard targets across Cloud Run tasks", async () => {
  const sample = ["a", "b", "c", "d", "e"];
  assert.deepEqual(shardTargets(sample, { taskIndex: 0, taskCount: 2 }), ["a", "c", "e"]);
  assert.deepEqual(shardTargets(sample, { taskIndex: 1, taskCount: 2 }), ["b", "d"]);
  assert.deepEqual(shardTargets(sample, { taskIndex: 0, taskCount: 1 }), sample);

  const tmpRepo = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-render-shard-test-"));
  try {
    const targetList = [
      { kind: "sketch", slug: "01-a", key: "sketch/01-a", digest: "dig1" },
      { kind: "sketch", slug: "02-b", key: "sketch/02-b", digest: "dig2" },
      { kind: "sketch", slug: "03-c", key: "sketch/03-c", digest: "dig3" }
    ];
    const renderedKeys = [];
    const logs = [];
    const mockRun = async (_cmd, args) => {
      if (args.includes("--list-json")) return JSON.stringify(targetList);
      const targetKey = args[args.indexOf("--render") + 1];
      renderedKeys.push(targetKey);
      return JSON.stringify({
        status: "skipped",
        reason: "static",
        kind: "sketch",
        slug: targetKey.split("/")[1],
        key: targetKey,
        digest: "dig"
      });
    };

    let manifestState = { version: 1, updated_at: null, items: {} };
    const mockGcs = {
      downloadJsonIfExists: async () => structuredClone(manifestState),
      objectExists: async () => false,
      uploadFile: async () => "",
      uploadJson: async () => "",
      updateJsonAtomic: async ({ mutate }) => {
        manifestState = await mutate(structuredClone(manifestState));
        return { updated: true, data: manifestState };
      },
      deleteObjectIfExists: async () => true
    };

    const summary = await runRenderLoops({
      env: { MEDIA_BUCKET: "test-media-bucket", CLOUD_RUN_TASK_INDEX: "1", CLOUD_RUN_TASK_COUNT: "2" },
      localRepoDir: tmpRepo,
      run: mockRun,
      storageFactory: () => ({}),
      gcs: mockGcs,
      log: (msg) => logs.push(msg)
    });

    assert.equal(summary.taskIndex, 1);
    assert.equal(summary.taskCount, 2);
    assert.equal(summary.assignedCount, 1);
    assert.deepEqual(renderedKeys, ["sketch/02-b"]);
    assert.ok(logs.some((line) => line.includes("[render-loops] task=2/2")));
    assert.ok(logs.some((line) => line.includes("[render-loops] start sketch/02-b")));
  } finally {
    fs.rmSync(tmpRepo, { recursive: true, force: true });
  }
});

test("updateJsonAtomic retries on 412 precondition failure and succeeds", async () => {
  let generation = 10;
  let stored = { version: 1, items: { existing: true } };
  let saveAttempts = 0;

  const mockStorage = {
    bucket: () => ({
      file: () => ({
        getMetadata: async () => [{ generation }],
        download: async () => [Buffer.from(JSON.stringify(stored))],
        save: async (body, opts) => {
          saveAttempts += 1;
          if (saveAttempts === 1) {
            // Simulate a concurrent writer bumping generation between read and save.
            generation = 11;
            stored = { version: 1, items: { existing: true, concurrent: true } };
            const err = Object.assign(new Error("Precondition failed"), { code: 412 });
            throw err;
          }
          assert.equal(opts.preconditionOpts.ifGenerationMatch, 11);
          stored = JSON.parse(body);
          generation += 1;
        }
      })
    })
  };

  const result = await updateJsonAtomic({
    bucketName: "test-bucket",
    objectPath: "manifest.json",
    storage: mockStorage,
    mutate: (curr) => ({ ...curr, items: { ...curr.items, added: true } })
  });

  assert.equal(saveAttempts, 2);
  assert.equal(result.updated, true);
  assert.deepEqual(result.data.items, { existing: true, concurrent: true, added: true });
});

test("buildRenderMetadata includes Cloud Run worker context only when CLOUD_RUN_EXECUTION is set", () => {
  const baseArgs = {
    target: { kind: "sketch", slug: "68-duck", digest: "abc123" },
    result: {
      digest: "abc123",
      width: 1080,
      height: 1920,
      fps: 30,
      frame_count: 180,
      duration: 12.0,
      loops: 2,
      crf: 18,
      preset: "medium",
      size_bytes: 1313890
    },
    objectPath: "mp4/sketch/68-duck/abc123.mp4",
    renderSeconds: 192.8,
    crf: 18,
    preset: "medium",
    renderedAt: "2026-12-16T00:23:49.841Z"
  };

  const localMeta = buildRenderMetadata({ ...baseArgs, env: {} });
  assert.equal(localMeta.worker, undefined);
  assert.equal(localMeta.render_seconds, 192.8);
  assert.equal(localMeta.frame_count, 180);

  const cloudMeta = buildRenderMetadata({
    ...baseArgs,
    env: {
      CLOUD_RUN_EXECUTION: "asobi-render-job-cxgvv",
      CLOUD_RUN_TASK_INDEX: "2",
      CLOUD_RUN_TASK_COUNT: "8",
      WORKER_CPU: "8",
      WORKER_MEMORY: "8Gi"
    }
  });
  assert.deepEqual(cloudMeta.worker, {
    execution_name: "asobi-render-job-cxgvv",
    task_index: 2,
    task_count: 8,
    cpu: "8",
    memory: "8Gi"
  });
});

test("runCmdResult kills hanging child processes when timeoutMs expires", async () => {
  const res = await runCmdResult(process.execPath, ["-e", "setTimeout(() => {}, 5000)"], {
    timeoutMs: 80
  });
  assert.equal(res.code, 124);
  assert.match(res.stderr, /timed out/i);
});

test("buildCloudRunLogUrl formats service Cloud Logging URLs, execution URLs, and job fallback", () => {
  const serviceUrl = buildCloudRunLogUrl({
    projectId: "asobi-me-agent",
    region: "us-central1",
    serviceName: "asobi-build-worker",
    deliveryId: "del-123"
  });
  assert.ok(serviceUrl?.startsWith("https://console.cloud.google.com/logs/query;query="));
  assert.match(decodeURIComponent(serviceUrl || ""), /resource\.type="cloud_run_revision"/);
  assert.match(decodeURIComponent(serviceUrl || ""), /resource\.labels\.service_name="asobi-build-worker"/);
  assert.match(decodeURIComponent(serviceUrl || ""), /jsonPayload\.deliveryId="del-123"/);

  assert.equal(
    buildCloudRunLogUrl({
      projectId: "asobi-me-agent",
      region: "us-central1",
      jobName: "asobi-build-job",
      executionName: "asobi-build-job-abc12"
    }),
    "https://console.cloud.google.com/run/jobs/executions/details/us-central1/asobi-build-job-abc12/logs?project=asobi-me-agent"
  );
  assert.equal(
    buildCloudRunLogUrl({
      projectId: "asobi-me-agent",
      region: "us-central1",
      jobName: "asobi-build-job"
    }),
    "https://console.cloud.google.com/run/jobs/details/us-central1/asobi-build-job/logs?project=asobi-me-agent"
  );
  assert.equal(buildCloudRunLogUrl({ region: "us-central1", jobName: "asobi-build-job" }), null);
  assert.equal(buildCloudRunLogUrl({ projectId: "asobi-me-agent", region: "us-central1" }), null);
});

test("uploadDirectory and downloadDirectory transfer files concurrently with bounded pool", async () => {
  const tmpSrc = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-gcs-src-"));
  const tmpDst = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-gcs-dst-"));
  try {
    fs.mkdirSync(path.join(tmpSrc, "nested"), { recursive: true });
    fs.writeFileSync(path.join(tmpSrc, "a.html"), "<h1>a</h1>");
    fs.writeFileSync(path.join(tmpSrc, "b.svg"), "<svg/>");
    fs.writeFileSync(path.join(tmpSrc, "nested", "c.json"), '{"ok":true}');

    const store = new Map();
    const fakeStorage = {
      bucket: () => ({
        upload: async (localPath, { destination }) => {
          store.set(destination, fs.readFileSync(localPath));
        },
        getFiles: async ({ prefix }) => [
          [...store.keys()]
            .filter((k) => k.startsWith(prefix))
            .map((name) => ({
              name,
              download: async ({ destination }) => {
                fs.writeFileSync(destination, store.get(name));
              }
            }))
        ]
      })
    };

    const up = await uploadDirectory({
      bucketName: "test-bucket",
      localDir: tmpSrc,
      prefix: "pr-previews/pr-1",
      concurrency: 2,
      storage: fakeStorage
    });
    assert.equal(up.uploaded.length, 3);
    assert.equal(store.size, 3);

    const down = await downloadDirectory({
      bucketName: "test-bucket",
      prefix: "pr-previews/pr-1",
      localDir: tmpDst,
      concurrency: 2,
      storage: fakeStorage
    });
    assert.equal(down.downloaded.length, 3);
    assert.equal(fs.readFileSync(path.join(tmpDst, "a.html"), "utf8"), "<h1>a</h1>");
    assert.equal(fs.readFileSync(path.join(tmpDst, "nested", "c.json"), "utf8"), '{"ok":true}');
  } finally {
    fs.rmSync(tmpSrc, { recursive: true, force: true });
    fs.rmSync(tmpDst, { recursive: true, force: true });
  }
});

test("extractStatusTags, stripStatusTags, and invokeGemini stream chunked <status> tags cleanly", async () => {
  assert.deepEqual(
    extractStatusTags("<status>Exploring palette</status>\nHello\n<status>Writing sketch code</status>"),
    ["Exploring palette", "Writing sketch code"]
  );
  assert.deepEqual(extractStatusTags("<status>unclosed tag\nnext line"), []);

  assert.equal(
    stripStatusTags("<status>Exploring palette</status>\n\nHere is the final answer.\n<status>Wrapping up</status>\n"),
    "Here is the final answer."
  );

  // Mock Gemini CLI streaming chunk-split <status> tags across multiple message events + tool calls
  const fakeSpawn = () => {
    /** @type {any} */
    const child = new EventEmitter();
    child.stdout = new EventEmitter();
    child.stderr = new EventEmitter();

    queueMicrotask(() => {
      const lines = [
        JSON.stringify({ type: "message", role: "assistant", content: "<status>Design", delta: true }),
        JSON.stringify({ type: "message", role: "assistant", content: "ing the petal sway</status>\n", delta: true }),
        JSON.stringify({
          type: "tool_use",
          tool_id: "t1",
          tool_name: "write_file",
          parameters: { file_path: "sketches/20-petal/sketch.rb" }
        }),
        JSON.stringify({ type: "tool_result", tool_id: "t1", status: "success" }),
        JSON.stringify({
          type: "message",
          role: "assistant",
          content: "<status>Verifying export</status>\nBuilt the sketch cleanly!",
          delta: true
        }),
        JSON.stringify({ type: "result", status: "success", stats: { input_tokens: 100, output_tokens: 40 } })
      ];
      child.stdout.emit("data", Buffer.from(`${lines.join("\n")}\n`));
      child.emit("close", 0);
    });
    return child;
  };

  const tracker = new StatusTracker({ command: "build_sketch", model: "gemini-4-neon", startedAtMs: 1000 });
  const output = await invokeGemini({
    prompt: "Build petal sketch",
    model: "gemini-4-neon",
    cwd: process.cwd(),
    tracker,
    spawnImpl: fakeSpawn
  });

  assert.equal(output, "Built the sketch cleanly!");
  // Tool hint should be suppressed once explicit <status> tags are emitted
  assert.deepEqual(
    tracker.statusHistory.map((e) => e.text),
    ["Designing the petal sway", "Verifying export"]
  );
  assert.deepEqual(
    tracker.statusHistory.map((e) => e.source),
    ["agent", "agent"]
  );
});

test("inferToolHint and StatusTracker preserve status history, fallback hints, and collapsed trace", async () => {
  assert.equal(inferToolHint("read_file", { file_path: "AGENTS.md" }), "Reading studio guidelines & skills");
  assert.equal(
    inferToolHint("read_file", { file_path: "lib/studio/ease.rb" }),
    "Exploring existing studio pieces & primitives"
  );
  assert.equal(inferToolHint("write_file", { file_path: "sketches/20-foo/SPEC.md" }), "Drafting SPEC.md");
  assert.equal(
    inferToolHint("replace", { file_path: "sketches/20-foo/sketch.rb" }),
    "Writing Ruby sketch/sequence code"
  );
  assert.equal(
    inferToolHint("run_shell_command", { command: "bundle exec bin/rubocop sketches/20-foo/sketch.rb" }),
    "Linting Ruby code with RuboCop"
  );
  assert.equal(
    inferToolHint("run_shell_command", { command: "bundle exec bin/export 20-foo" }),
    "Exporting & verifying preview output"
  );
  assert.equal(inferToolHint("unknown_tool", {}), null);

  const tracker = new StatusTracker({
    command: "build_sketch",
    model: "gemini-4-neon",
    startedAtMs: 1000,
    maxVisibleStatusLines: 3
  });

  await tracker.startStep("Running Gemini (gemini-4-neon)", 2000);
  // Tool hints fire before any explicit <status> tag, deduplicating consecutive identical hints
  tracker.recordToolUse({ toolId: "c1", toolName: "read_file", parameters: { file_path: "lib/studio/ease.rb" } }, 3000);
  tracker.recordToolUse(
    { toolId: "c2", toolName: "read_file", parameters: { file_path: "lib/studio/color.rb" } },
    5000
  );
  tracker.recordToolUse(
    { toolId: "c3", toolName: "write_file", parameters: { file_path: "sketches/20-foo/SPEC.md" } },
    8000
  );

  // Explicit <status> takes over and suppresses subsequent tool hints
  tracker.setStatus("Animating swaying petals", { source: "agent" }, 14000);
  tracker.recordToolUse(
    { toolId: "c4", toolName: "write_file", parameters: { file_path: "sketches/20-foo/sketch.rb" } },
    16000
  );
  tracker.setStatus("Polishing color ramp", { source: "agent" }, 20000);

  const liveRendered = tracker.render(25000);
  assert.match(liveRendered, /_…and 1 earlier update_/);
  assert.match(liveRendered, /- ✓ Drafting SPEC\.md \(`6s`\)/);
  assert.match(liveRendered, /- ✓ Animating swaying petals \(`6s`\)/);
  assert.match(liveRendered, /- 💭 _Polishing color ramp_/);

  // History persists across startStep and marks active entry complete
  await tracker.startStep("Committing & pushing branch", 26000);
  const trace = tracker.formatStatusTrace(28000);
  assert.match(trace, /<summary>💭 Agent status history \(4 updates\)<\/summary>/);
  assert.match(trace, /- ✓ Exploring existing studio pieces & primitives \(`5s`\)/);
  assert.match(trace, /- ✓ Drafting SPEC\.md \(`6s`\)/);
  assert.match(trace, /- ✓ Animating swaying petals \(`6s`\)/);
  assert.match(trace, /- ✓ Polishing color ramp \(`6s`\)/);
});

test("buildAgentPrompt instructs <status> tags and cleanHistoricalCommentBody strips saved status trace", () => {
  const prompt = buildAgentPrompt({
    mode: "build_sketch",
    issue: { number: 12, title: "Petals", user: { login: "jwenerd" }, body: "Swaying petals" },
    comments: [],
    triggerBody: "/build sketch"
  });
  assert.match(prompt, /<status>\.\.\.<\/status>/);

  const botComment = {
    user: { login: "asobi-agent[bot]", type: "Bot" },
    body: [
      "Built the petal sketch.",
      "",
      "### What I did",
      "- Created sketch.",
      "",
      "<details>",
      "<summary>💭 Agent status history (2 updates)</summary>",
      "",
      "- ✓ Exploring studio (`3s`)",
      "- ✓ Writing code (`12s`)",
      "",
      "</details>",
      "",
      "_Completed in 18s · `gemini-4-neon` · 4 tool calls_"
    ].join("\n")
  };
  assert.equal(cleanHistoricalCommentBody(botComment), "Built the petal sketch.");
});

test("parseCliArgs and parseRenderLoopsArgs parse worker CLI flags cleanly", () => {
  assert.deepEqual(parseCliArgs(["--local-fixture", "fix.json", "--dry-run", "--invoke-gemini"]), {
    localFixture: "fix.json",
    dryRun: true,
    invokeGemini: true
  });
  assert.deepEqual(parseRenderLoopsArgs(["--local-repo", "/tmp/repo", "--dry-run", "--force", "--targets", "a,b"]), {
    localRepoDir: "/tmp/repo",
    dryRun: true,
    forceOverride: true,
    targetFilterOverride: "a,b",
    help: false
  });
  assert.equal(parseRenderLoopsArgs(["--help"]).help, true);
});

test("downloadAttachments retries transient 503 responses and sends timeout AbortSignal", async () => {
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-img-retry-test-"));
  try {
    let attempts = 0;
    const saved = await downloadAttachments({
      urls: ["https://github.com/user-attachments/assets/retry-me"],
      destDir: tmpDir,
      token: "ghs_test",
      sleepImpl: async () => {},
      fetchImpl: async (_url, init) => {
        attempts += 1;
        assert.ok(init?.signal instanceof AbortSignal);
        if (attempts === 1) {
          return new Response("busy", { status: 503 });
        }
        return new Response(Buffer.from([137, 80, 78, 71]), {
          status: 200,
          headers: { "content-type": "image/png" }
        });
      }
    });
    assert.equal(attempts, 2);
    assert.equal(saved.length, 1);
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
});

test("paramsFromEnv and createWorkerServer handle /healthz, validation, and POST /run cleanly", async () => {
  const envParams = paramsFromEnv({
    ISSUE_NUMBER: "84",
    PR_NUMBER: "86",
    COMMENT_ID: "901",
    JOB_TYPE: "build",
    COMMAND: "pr_iterate",
    RESET_SESSION: "1",
    STATUS_COMMENT_ID: "555",
    DISPATCHED_AT_MS: "1700000000000",
    AGENT_BRANCH: "agent/issue-84",
    GITHUB_DELIVERY_ID: "del-9"
  });
  assert.equal(envParams.issueNumber, 84);
  assert.equal(envParams.prNumber, 86);
  assert.equal(envParams.resetSession, true);
  assert.equal(envParams.branch, "agent/issue-84");
  assert.equal(envParams.deliveryId, "del-9");

  /** @type {any[]} */
  const received = [];
  const server = createWorkerServer({
    runWorker: async (payload, opts) => {
      received.push({ payload, opts });
      return { succeeded: true };
    }
  });
  assert.equal(server.requestTimeout, 0);

  await new Promise((resolve) => server.listen(0, "127.0.0.1", () => resolve(undefined)));
  const addr = server.address();
  const baseUrl = `http://127.0.0.1:${typeof addr === "object" && addr ? addr.port : 0}`;
  try {
    const health = await fetch(`${baseUrl}/healthz`);
    assert.equal(health.status, 200);
    assert.deepEqual(await health.json(), { status: "ok" });

    const notFound = await fetch(`${baseUrl}/unknown`);
    assert.equal(notFound.status, 404);

    const badJson = await fetch(`${baseUrl}/run`, { method: "POST", body: "not-json" });
    assert.equal(badJson.status, 400);

    const missingIssue = await fetch(`${baseUrl}/run`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ command: "concept" })
    });
    assert.equal(missingIssue.status, 400);

    const runRes = await fetch(`${baseUrl}/run`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ issueNumber: 84, jobType: "build", command: "build_sketch" })
    });
    assert.equal(runRes.status, 200);
    assert.deepEqual(await runRes.json(), { ok: true, succeeded: true });
    assert.equal(received.length, 1);
    assert.equal(received[0].payload.issueNumber, 84);
    assert.deepEqual(received[0].opts, { exitOnFailure: false });
  } finally {
    await new Promise((resolve) => server.close(() => resolve(undefined)));
  }
});

test("resolveBuildPrTitle reads SPEC.md H1, ensures slug number prefix, and falls back to piece.slug", () => {
  const tmpRepo = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-build-pr-title-"));
  try {
    // 1. Standard `# NN — Title` SPEC.md
    const sketchDir = path.join(tmpRepo, "sketches", "28-retinal-buzz");
    fs.mkdirSync(sketchDir, { recursive: true });
    fs.writeFileSync(path.join(sketchDir, "SPEC.md"), "# 28 — Retinal Buzz\n\n- **Slug**: `28-retinal-buzz`\n");
    assert.equal(
      resolveBuildPrTitle({ repoDir: tmpRepo, piece: { kind: "sketch", slug: "28-retinal-buzz" } }),
      "Sketch: 28 — Retinal Buzz"
    );

    // 2. Sequence SPEC.md with H1 omitting the leading number -> prepends NN from slug
    const seqDir = path.join(tmpRepo, "sequences", "09-cloud-forms-rolls");
    fs.mkdirSync(seqDir, { recursive: true });
    fs.writeFileSync(path.join(seqDir, "SPEC.md"), "# Cloud Forms & Rolls #\n\n## Concept\n");
    assert.equal(
      resolveBuildPrTitle({ repoDir: tmpRepo, piece: { kind: "sequence", slug: "09-cloud-forms-rolls" } }),
      "Sequence: 09 — Cloud Forms & Rolls"
    );

    // 3. Missing SPEC.md or missing H1 -> falls back cleanly to piece.slug
    const noSpecDir = path.join(tmpRepo, "sketches", "30-cloud-forms-rolls");
    fs.mkdirSync(noSpecDir, { recursive: true });
    assert.equal(
      resolveBuildPrTitle({ repoDir: tmpRepo, piece: { kind: "sketch", slug: "30-cloud-forms-rolls" } }),
      "Sketch: 30-cloud-forms-rolls"
    );
    fs.writeFileSync(path.join(noSpecDir, "SPEC.md"), "- **Category**: generative\n");
    assert.equal(readMarkdownH1(path.join(noSpecDir, "SPEC.md")), "");
    assert.equal(
      resolveBuildPrTitle({ repoDir: tmpRepo, piece: { kind: "sketch", slug: "30-cloud-forms-rolls" } }),
      "Sketch: 30-cloud-forms-rolls"
    );
  } finally {
    fs.rmSync(tmpRepo, { recursive: true, force: true });
  }
});

test("resolveBankPrTitle reads banked ideas/ markdown H1 and falls back cleanly", () => {
  const tmpRepo = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-bank-pr-title-"));
  try {
    const ideaPath = path.join(tmpRepo, "ideas", "sketches", "tidal-night-pond.md");
    fs.mkdirSync(path.dirname(ideaPath), { recursive: true });
    fs.writeFileSync(ideaPath, "# Tidal Night Pond\n\n- **Kind**: Sketch\n");
    fs.writeFileSync(path.join(tmpRepo, "ideas", "README.md"), "# Ideas Index\n");

    assert.equal(
      resolveBankPrTitle({
        repoDir: tmpRepo,
        changedFiles: ["ideas/README.md", "ideas/sketches/tidal-night-pond.md"],
        issue: { title: "[Concept] pond" },
        issueNumber: 92
      }),
      "docs(ideas): Tidal Night Pond"
    );

    // Falls back to filename slug if no H1
    const noH1Path = path.join(tmpRepo, "ideas", "concepts", "cloud-rolls.md");
    fs.mkdirSync(path.dirname(noH1Path), { recursive: true });
    fs.writeFileSync(noH1Path, "No heading yet\n");
    assert.equal(
      resolveBankPrTitle({
        repoDir: tmpRepo,
        changedFiles: ["ideas/concepts/cloud-rolls.md"],
        issue: { title: "[Concept] clouds" },
        issueNumber: 93
      }),
      "docs(ideas): cloud-rolls"
    );

    // Falls back to cleaned issue title when only README.md changed
    assert.equal(
      resolveBankPrTitle({
        repoDir: tmpRepo,
        changedFiles: ["ideas/README.md"],
        issue: { title: "[Concept] Quiet Moss" },
        issueNumber: 94
      }),
      "docs(ideas): Quiet Moss"
    );
  } finally {
    fs.rmSync(tmpRepo, { recursive: true, force: true });
  }
});

test("buildInitialPrBody and publishBuildOutcome put initial summary into PR description and keep follow-ups in comments", async () => {
  assert.equal(buildInitialPrBody({ issueNumber: 95, body: "" }), "Closes #95\n\nGenerated from Issue #95.");
  assert.equal(
    buildInitialPrBody({ issueNumber: 95, body: "Built sketch\n\n### What I did\n- Added sketch." }),
    "Closes #95\n\nGenerated from Issue #95.\n\n---\n\nBuilt sketch\n\n### What I did\n- Added sketch."
  );

  // 1. Initial PR creation updates PR description (no duplicate PR comment) and posts link on Issue
  /** @type {any[]} */
  const prUpdates = [];
  /** @type {any[]} */
  const replies = [];
  /** @type {any[]} */
  const labelOps = [];
  await publishBuildOutcome({
    createdPr: true,
    prNumberEnv: null,
    repoSlug: "jwenerd/asobi-me",
    issueNumber: 95,
    prNum: 96,
    prUrl: "https://github.com/jwenerd/asobi-me/pull/96",
    branch: "agent/issue-95",
    pieceSlug: "31-aloe-mouse-ponder",
    previewUrl: "https://example.com/preview",
    prComment: "Built and verified `31-aloe-mouse-ponder`.",
    token: "tok",
    formatFinalReply: ({ body }) => `${body}\n\n_Completed in 10s_`,
    publishFinalReply: async (args) => {
      replies.push(args);
    },
    updatePullRequestImpl: async (args) => {
      prUpdates.push(args);
    },
    removeLabelImpl: async (args) => {
      labelOps.push({ op: "remove", ...args });
    },
    addLabelsImpl: async (args) => {
      labelOps.push({ op: "add", ...args });
    }
  });

  assert.equal(prUpdates.length, 1);
  assert.equal(prUpdates[0].prNumber, 96);
  assert.match(prUpdates[0].body, /^Closes #95\n\nGenerated from Issue #95\.\n\n---\n\nBuilt and verified/);
  assert.match(prUpdates[0].body, /_Completed in 10s_$/);

  assert.equal(replies.length, 1);
  assert.equal(replies[0].targetIssueNumber, 95);
  assert.equal(replies[0].replaceStatus, true);
  assert.match(replies[0].body, /Draft PR opened for `31-aloe-mouse-ponder`/);

  assert.deepEqual(
    labelOps.map((l) => [l.op, l.label || l.labels]),
    [
      ["remove", "agent:concept"],
      ["add", ["agent:built"]]
    ]
  );

  // 2. Follow-up PR turn posts to PR comment thread without overwriting PR description
  prUpdates.length = 0;
  replies.length = 0;
  labelOps.length = 0;
  await publishBuildOutcome({
    createdPr: false,
    prNumberEnv: 96,
    repoSlug: "jwenerd/asobi-me",
    issueNumber: 96,
    prNum: 96,
    prUrl: "https://github.com/jwenerd/asobi-me/pull/96",
    branch: "agent/issue-95",
    pieceSlug: "31-aloe-mouse-ponder",
    previewUrl: "https://example.com/preview",
    prComment: "Updated v2.",
    token: "tok",
    formatFinalReply: ({ body }) => `${body}\n\n_Completed in 5s_`,
    publishFinalReply: async (args) => {
      replies.push(args);
    },
    updatePullRequestImpl: async (args) => {
      prUpdates.push(args);
    },
    removeLabelImpl: async (args) => {
      labelOps.push({ op: "remove", ...args });
    },
    addLabelsImpl: async (args) => {
      labelOps.push({ op: "add", ...args });
    }
  });

  assert.equal(prUpdates.length, 0);
  assert.equal(labelOps.length, 0);
  assert.equal(replies.length, 1);
  assert.equal(replies[0].targetIssueNumber, 96);
  assert.equal(replies[0].body, "Updated v2.");
  assert.equal(replies[0].replaceStatus, true);
});
