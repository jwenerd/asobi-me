import fs from "node:fs";
import path from "node:path";

import { STATUS_COMMENT_PREFIX } from "../../shared/status.mjs";

/**
 * Extracts `"sketch"` or `"sequence"` from the `### Target Format` section of an issue body,
 * stripping HTML comments and markdown wrappers. Returns `null` for `undecided` or missing sections.
 *
 * @param {string | null | undefined} body
 * @returns {"sketch" | "sequence" | null}
 */
export function parseTargetFormat(body) {
  const clean = String(body ?? "").replace(/<!--[\s\S]*?-->/g, "");
  const sectionMatch = clean.match(/(?:^|\n)#{1,6}\s*Target Format\b[^\n]*\n([\s\S]*?)(?=\n#{1,6}\s|\s*$)/i);
  if (!sectionMatch) return null;

  const value = sectionMatch[1]
    .replace(/[`*_~]/g, "")
    .trim()
    .toLowerCase();
  if (/^sketch\b/.test(value)) return "sketch";
  if (/^sequence\b/.test(value)) return "sequence";
  return null;
}

export function resolveSkillPaths({
  mode,
  skillName = "",
  buildTarget = "",
  triggerBody = "",
  existingBranchFiles = [],
  loadedSkills = [],
  issue = null
}) {
  if (mode === "skill" && skillName) {
    return [`.agents/skills/${skillName}/SKILL.md`];
  }
  if (mode === "bank") {
    return [".agents/skills/studio-ideas/SKILL.md"];
  }
  if (mode === "build_sketch") {
    return [".agents/skills/sketch-build/SKILL.md", ".agents/skills/asobi/SKILL.md"];
  }
  if (mode === "build_sequence") {
    return [".agents/skills/sequence-build/SKILL.md", ".agents/skills/studio-sequences/SKILL.md"];
  }
  if (mode === "build") {
    const resolvedTarget = buildTarget || parseTargetFormat(issue?.body);
    if (resolvedTarget === "sketch") {
      return [".agents/skills/sketch-build/SKILL.md", ".agents/skills/asobi/SKILL.md"];
    }
    if (resolvedTarget === "sequence") {
      return [".agents/skills/sequence-build/SKILL.md", ".agents/skills/studio-sequences/SKILL.md"];
    }
    return [
      ".agents/skills/sketch-build/SKILL.md",
      ".agents/skills/asobi/SKILL.md",
      ".agents/skills/sequence-build/SKILL.md",
      ".agents/skills/studio-sequences/SKILL.md"
    ];
  }
  if (mode === "pr_iterate") {
    const hasSequence = existingBranchFiles.some((f) => String(f).startsWith("sequences/"));
    const hasSketch = existingBranchFiles.some((f) => String(f).startsWith("sketches/"));
    const hasIdeas = existingBranchFiles.some((f) => String(f).startsWith("ideas/"));
    if (hasSequence && !hasSketch) {
      return [".agents/skills/sequence-build/SKILL.md", ".agents/skills/studio-sequences/SKILL.md"];
    }
    if (hasSketch && !hasSequence) {
      return [".agents/skills/sketch-build/SKILL.md", ".agents/skills/asobi/SKILL.md"];
    }
    if (hasIdeas && !hasSketch && !hasSequence) {
      return [".agents/skills/studio-ideas/SKILL.md"];
    }
    return [
      ".agents/skills/sketch-build/SKILL.md",
      ".agents/skills/sequence-build/SKILL.md",
      ".agents/skills/asobi/SKILL.md"
    ];
  }

  // Concept mode: pick sketch-grill vs sequence-grill; never re-switch mid-thread on casual mentions
  if (buildTarget === "sequence") {
    return [".agents/skills/sequence-grill/SKILL.md"];
  }
  const loaded = new Set(loadedSkills);
  if (loaded.has(".agents/skills/sequence-grill/SKILL.md")) {
    return [".agents/skills/sequence-grill/SKILL.md"];
  }
  if (loaded.has(".agents/skills/sketch-grill/SKILL.md")) {
    return [".agents/skills/sketch-grill/SKILL.md"];
  }

  const issueTarget = parseTargetFormat(issue?.body);
  if (issueTarget === "sequence") {
    return [".agents/skills/sequence-grill/SKILL.md"];
  }
  if (issueTarget === "sketch") {
    return [".agents/skills/sketch-grill/SKILL.md"];
  }

  const cleanIssueBody = String(issue?.body ?? "").replace(/<!--[\s\S]*?-->/g, "");
  const initialContext = `${issue?.title ?? ""}\n${cleanIssueBody}\n${triggerBody ?? ""}`;
  if (/\bsequence\b/i.test(initialContext)) {
    return [".agents/skills/sequence-grill/SKILL.md"];
  }
  return [".agents/skills/sketch-grill/SKILL.md"];
}

function listSubdirs(dirPath) {
  if (!dirPath || !fs.existsSync(dirPath)) return [];
  return fs
    .readdirSync(dirPath, { withFileTypes: true })
    .filter((d) => d.isDirectory() && !d.name.startsWith("."))
    .map((d) => d.name)
    .sort();
}

function listRubyFiles(dirPath) {
  if (!dirPath || !fs.existsSync(dirPath)) return [];
  return fs
    .readdirSync(dirPath, { withFileTypes: true })
    .filter((d) => d.isFile() && d.name.endsWith(".rb"))
    .map((d) => d.name)
    .sort();
}

function listFontFiles(dirPath) {
  if (!dirPath || !fs.existsSync(dirPath)) return [];
  return fs
    .readdirSync(dirPath, { withFileTypes: true })
    .filter((d) => d.isFile() && /\.(ttf|otf|woff)$/i.test(d.name))
    .map((d) => d.name)
    .sort();
}

function nextSequentialNumber(slugs) {
  let max = 0;
  for (const slug of slugs) {
    const m = slug.match(/^(\d+)-/);
    if (m) {
      const n = Number(m[1]);
      if (Number.isFinite(n) && n > max) max = n;
    }
  }
  return String(max + 1).padStart(2, "0");
}

export function buildRepoMap(repoDir) {
  if (!repoDir || !fs.existsSync(repoDir)) return "";

  const sketches = listSubdirs(path.join(repoDir, "sketches"));
  const sequences = listSubdirs(path.join(repoDir, "sequences"));
  const studioLibs = listRubyFiles(path.join(repoDir, "lib", "studio"));
  const seqLibs = listRubyFiles(path.join(repoDir, "lib", "studio", "sequence"));
  const fontFiles = listFontFiles(path.join(repoDir, "assets", "fonts"));

  if (sketches.length === 0 && sequences.length === 0 && studioLibs.length === 0) {
    return "";
  }

  const nextSketch = nextSequentialNumber(sketches);
  const nextSequence = nextSequentialNumber(sequences);

  const lines = [
    "## Repository Map (Auto-Generated Snapshot)",
    `- **Next sketch number:** \`${nextSketch}\` (existing sketches: ${sketches.map((s) => `\`${s}\``).join(", ") || "none"})`,
    `- **Next sequence number:** \`${nextSequence}\` (existing sequences: ${sequences.map((s) => `\`${s}\``).join(", ") || "none"})`,
    `- **\`lib/studio/\` files:** ${studioLibs.map((f) => `\`${f}\``).join(", ") || "none"}`
  ];
  if (seqLibs.length > 0) {
    lines.push(`- **\`lib/studio/sequence/\` files:** ${seqLibs.map((f) => `\`${f}\``).join(", ")}`);
  }
  lines.push(
    `- **\`assets/fonts/\` files:** ${fontFiles.map((f) => `\`${f}\``).join(", ") || "none"} (fetch additional Google Fonts via \`bin/fetch-font "<Family>" --weight <W>\`)`
  );
  lines.push(
    "- Use this snapshot directly instead of running `ls` on `sketches/`, `sequences/`, `lib/studio/`, or `assets/fonts/`."
  );
  return lines.join("\n");
}

export function inlineMarkdownFiles(repoDir, relPaths = []) {
  if (!repoDir || !fs.existsSync(repoDir)) return { text: "", inlinedPaths: [] };

  const blocks = [];
  const inlinedPaths = [];
  for (const relPath of relPaths) {
    const fullPath = path.join(repoDir, relPath);
    if (!fs.existsSync(fullPath)) continue;
    const content = fs.readFileSync(fullPath, "utf8").trim();
    if (!content) continue;
    inlinedPaths.push(relPath);
    blocks.push(`### Inlined Reference: \`${relPath}\`\n\n${content}`);
  }
  return {
    text: blocks.join("\n\n---\n\n"),
    inlinedPaths
  };
}

export function cleanHistoricalCommentBody(comment) {
  let body = String(comment?.body ?? "").trim();
  const isBot = comment?.user?.type === "Bot" || /\[bot\]$/i.test(String(comment?.user?.login ?? ""));
  if (!isBot || !body) return body;

  body = body.replace(/\r?\n+_Completed in [^\n]+_\s*$/i, "").trim();
  body = body.replace(/\r?\n*<details>\s*<summary>💭 Agent status history[\s\S]*?<\/details>\s*$/i, "").trim();
  body = stripTrailingUxFooter(body);
  body = body.replace(/\r?\n+!\[Preview Thumbnail\]\([^)]+\)/gi, "").trim();
  return body;
}

export function formatThreadTranscript(issue, comments = [], { excludeCommentIds = [] } = {}) {
  const excluded = new Set(excludeCommentIds.filter((id) => id != null).map((id) => String(id)));
  const parts = [
    `### Issue / PR #${issue.number}: ${issue.title}`,
    `**Author:** @${issue.user?.login ?? "unknown"}`,
    issue.body ? issue.body.trim() : "(no body)"
  ];

  const renderedComments = [];
  for (const c of comments) {
    if (c?.id != null && excluded.has(String(c.id))) continue;
    const rawBody = String(c?.body ?? "").trim();
    if (rawBody.startsWith(STATUS_COMMENT_PREFIX)) continue;
    const cleaned = cleanHistoricalCommentBody(c);
    if (!cleaned) continue;
    renderedComments.push(`\n**@${c.user?.login ?? "unknown"}** (${c.created_at ?? ""}):\n${cleaned}`);
  }

  if (renderedComments.length > 0) {
    parts.push("\n### Thread Comments", ...renderedComments);
  }
  return parts.join("\n");
}

export function formatTurnFooter({ summaryBullets = [], options = [] }) {
  const summaryLines = summaryBullets.map((b) => `- ${b}`).join("\n");
  const optionLines = options.map((o) => `- ${o}`).join("\n");
  return [
    "### What I did",
    summaryLines || "- Completed the requested step.",
    "",
    "### Next steps / Options",
    optionLines || "- Reply in this thread to continue iterating."
  ].join("\n");
}

export function stripTrailingUxFooter(markdown) {
  return String(markdown ?? "")
    .replace(/(?:\r?\n+---)?\r?\n+###\s+What I did[\s\S]*$/i, "")
    .trim();
}

export function ensureUxFooter(markdown, { issueNumber, targetFormat = null }) {
  if (/###\s+What I did/i.test(markdown) && /###\s+Next steps/i.test(markdown)) {
    return markdown;
  }
  const buildLabel =
    targetFormat === "sketch" || targetFormat === "sequence" ? `this ${targetFormat}` : "the settled piece";
  const footer = formatTurnFooter({
    summaryBullets: [`Brainstormed concept updates for Issue #${issueNumber}.`],
    options: [
      "Reply in this thread to refine the idea or answer the questions above.",
      "Comment `/bank` to save this concept to `ideas/` via PR without building code yet.",
      `Comment \`/build\` to build ${buildLabel} and open a live Draft PR preview.`,
      "Prefix any reply or command with `/neon` for higher reasoning or `/fast` to use the faster model."
    ]
  });
  return `${markdown.trim()}\n\n${footer}`;
}

/**
 * @param {{ mode: string, bankKind?: string, issue?: { body?: string | null, pull_request?: unknown }, existingBranchFiles?: string[] }} params
 */
function buildTaskInstructions({ mode, bankKind = "", issue = {}, existingBranchFiles = [] }) {
  if (mode === "concept" || (mode === "skill" && !issue.pull_request)) {
    const targetFormat = parseTargetFormat(issue?.body);
    const buildOptionRule =
      targetFormat === "sketch" || targetFormat === "sequence"
        ? "- In `### Next steps / Options`, include: answering the questions, `/bank` (to save the idea to `ideas/`), `/build` (auto-detects the settled format from the thread — do NOT list separate `/build sketch` and `/build sequence` commands), `/neon` (prefix any reply or command for higher reasoning), and `/fast` (prefix any reply or command to use the faster model)."
        : "- In `### Next steps / Options`, include: answering the questions, `/bank` (to save the idea to `ideas/`), `/build` (auto-detects the settled format once decided — only mention `/build sketch` or `/build sequence` if the target format is still undecided), `/neon` (prefix any reply or command for higher reasoning), and `/fast` (prefix any reply or command to use the faster model).";
    return [
      "## Task: Concept Brainstorming & Grilling (Read-Only Repo)",
      "- Do NOT create or modify repository files on a concept turn; only read additional files if truly needed.",
      "- Follow the inlined grill/idea skill to shape a clear creative direction (concept, palette, motion/structure, format: sketch vs sequence; surfaces/effects are optional and only pitched when creatively fitting).",
      "- Ask at most 2–3 sharp, high-leverage clarifying questions (with a recommended answer for each) so the user can reply quickly.",
      buildOptionRule
    ].join("\n");
  }
  if (mode === "bank") {
    return [
      `## Task: Bank Concept to ideas/ (mode: ${bankKind || "auto"})`,
      "- Follow the inlined `.agents/skills/studio-ideas/SKILL.md` to write the finalized concept/seed markdown into `ideas/concepts/`, `ideas/sketches/`, or `ideas/sequences/` (matching the thread) and update `ideas/README.md`.",
      "- Do NOT build Ruby sketch or sequence code.",
      "- Keep changes clean and valid Markdown; output a brief summary of the files created/updated."
    ].join("\n");
  }
  if (mode === "build") {
    return [
      "## Task: Build Sketch or Studio::Sequence from Thread",
      "- Determine whether to build a **sketch** (`sketches/<NN>-<slug>/`) or a **Studio::Sequence** (`sequences/<NN>-<slug>/`) from the latest settled direction in the thread (honoring any mid-thread format pivot over `### Target Format` in the initial issue).",
      "- Follow the matching inlined skills (`sketch-build` + `asobi` for a sketch; `sequence-build` + `studio-sequences` for a sequence). If the settled format differs from the pre-inlined skills, read the matching `.agents/skills/*/SKILL.md` files before writing code.",
      "- Use the Repository Map above to pick the next sequential `NN` slug under `sketches/` or `sequences/`.",
      "- Write `<kind>/<NN>-<slug>/SPEC.md` (with `# Title`, optional `- **Collections**:`, `- **Created**:`, `- **Status**:`, `- **Canvas / Paper**:`, `## Concept`) and the piece files (`sketch.rb`, or `sequence.rb` + `scenes/` / `transitions/`).",
      "- Verify the piece renders cleanly with `bundle exec bin/export <slug>` and fix any export/runtime issues (skip `bin/rubocop` and `rake test` — the outer worker runs `rubocop -a` before committing).",
      "- Output a concise summary of the piece created and verified."
    ].join("\n");
  }
  if (mode === "build_sketch") {
    return [
      "## Task: Build Sketch from Thread",
      "- Follow the inlined `sketch-build` and `asobi` skills.",
      "- Use the Repository Map above to pick the next sequential `NN` slug under `sketches/` (e.g. `sketches/<NN>-<slug>/`).",
      "- Write `sketches/<NN>-<slug>/SPEC.md` (with `# Title`, optional `- **Collections**:`, `- **Created**:`, `- **Status**:`, `- **Canvas / Paper**:`, `## Concept`) and `sketches/<NN>-<slug>/sketch.rb`.",
      "- Verify the sketch renders cleanly with `bundle exec bin/export <slug>` and fix any export/runtime issues (skip `bin/rubocop` and `rake test` — the outer worker runs `rubocop -a` before committing).",
      "- Output a concise summary of the sketch created and verified."
    ].join("\n");
  }
  if (mode === "build_sequence") {
    return [
      "## Task: Build Studio::Sequence from Thread",
      "- Follow the inlined `sequence-build` and `studio-sequences` skills.",
      "- Use the Repository Map above to pick the next sequential `NN` slug under `sequences/` (e.g. `sequences/<NN>-<slug>/`).",
      "- Write `sequences/<NN>-<slug>/SPEC.md`, `sequence.rb`, and its `scenes/` / `transitions/`.",
      "- Verify the sequence renders cleanly with `bundle exec bin/export <slug>` and fix any export/runtime issues (skip `bin/rubocop` and `rake test` — the outer worker runs `rubocop -a` before committing).",
      "- Output a concise summary of the sequence created and verified."
    ].join("\n");
  }

  const changedHint =
    existingBranchFiles.length > 0
      ? `Existing branch changes:\n${existingBranchFiles.map((f) => `- \`${f}\``).join("\n")}`
      : "";
  return [
    "## Task: Iterate on Existing Sketch or Sequence PR",
    changedHint,
    "- Apply the user's latest feedback to the sketch/sequence and update its `SPEC.md` if needed.",
    "- If you modified `.rb` files in this turn, verify with `bundle exec bin/export <slug>` until clean (skip `bin/rubocop` and `rake test` — the outer worker runs `rubocop -a` before committing).",
    "- Output a concise summary of the edits and verification results."
  ]
    .filter(Boolean)
    .join("\n");
}

function buildImageSection(attachmentPaths = []) {
  if (attachmentPaths.length === 0) return "";
  return [
    "## Attached Reference Images",
    "Inspect these downloaded local image files directly when planning colors, composition, or motion:",
    ...attachmentPaths.map((p) => `- \`${p}\``)
  ].join("\n");
}

export function buildAgentPrompt({
  mode,
  skillName = "",
  buildTarget = "",
  bankKind = "",
  issue,
  comments = [],
  attachmentPaths = [],
  triggerBody = "",
  existingBranchFiles = [],
  repoDir = null,
  triggerCommentId = null,
  statusCommentId = null
}) {
  const skills = resolveSkillPaths({ mode, skillName, buildTarget, triggerBody, existingBranchFiles, issue });
  const sortedSkills = [...skills].sort();
  const inlinedAgents = inlineMarkdownFiles(repoDir, ["AGENTS.md", ".agents/skills/_shared/surfaces-and-effects.md"]);
  const inlinedSkills = inlineMarkdownFiles(repoDir, sortedSkills);
  const hasInlinedDocs = inlinedAgents.inlinedPaths.length > 0 || inlinedSkills.inlinedPaths.length > 0;
  const repoMap = buildRepoMap(repoDir);
  const transcript = formatThreadTranscript(issue, comments, {
    excludeCommentIds: [statusCommentId, triggerCommentId].filter((id) => id != null)
  });
  const imageSection = buildImageSection(attachmentPaths);

  const skillReadRule = hasInlinedDocs
    ? "- `AGENTS.md`, the shared surfaces/effects reference, and the required skill file(s) are ALREADY INLINED below — do NOT spend tool calls re-reading them unless you need an additional unlisted file."
    : "- Always read `AGENTS.md` and the listed `.agents/skills/*/SKILL.md` file(s) before acting.";

  const headlessOverrides = [
    "## Headless Cloud Run Overrides (MANDATORY)",
    "- You are running headlessly inside a Cloud Run Job triggered from GitHub.",
    "- NEVER launch `bin/live`, `open`, `xdg-open`, or any browser preview server.",
    "- NEVER use interactive CLI UI tools like `ask_question` or wait for stdin.",
    "- NEVER run `git push`, `gh`, or post comments directly to GitHub — the outer Node worker handles git commits/pushes, PRs, GCS uploads, and posting comments.",
    "- NEVER run `bin/rubocop`, `rubocop`, `rake format`, `rake lint`, or `bundle exec rake test` in Cloud Run (even if mentioned in `AGENTS.md` or inlined skills) — the outer Node worker automatically auto-formats modified `.rb` files with `rubocop -a` right before committing and pushing. Only verify the piece with `bundle exec bin/export <slug>`.",
    skillReadRule
  ].join("\n");

  const uxContract = [
    "## Conversational UX Contract",
    "- Your final response MUST be clean, scannable GitHub-flavored Markdown.",
    "- Emit short, human-readable progress updates wrapped in `<status>...</status>` on their own line whenever you start a major phase (e.g. `<status>Designing the looping petal sway</status>`). Aim for ~3–8 concise phase updates per run rather than one per tool call; the worker displays them live in GitHub and strips the tags from your final reply.",
    "- Always end your final Markdown response with two sections:",
    "  1. `### What I did` — concise bullets of what you explored, decided, or changed.",
    "  2. `### Next steps / Options` — concrete options and exact slash commands the user can reply with next."
  ].join("\n");

  const taskInstructions = buildTaskInstructions({ mode, bankKind, issue, existingBranchFiles });
  const trimmedTrigger = String(triggerBody ?? "").trim();
  const trimmedIssueBody = String(issue?.body ?? "").trim();
  const includeLatestTrigger = Boolean(
    trimmedTrigger && (triggerCommentId != null || trimmedTrigger !== trimmedIssueBody)
  );

  // Static cross-mode prefix first (Overrides + UX + AGENTS.md) so even different modes
  // share Gemini's implicit prompt cache, followed by lane skills and dynamic per-turn context.
  return [
    "# Asobi Cloud Creative Agent Invocation",
    headlessOverrides,
    uxContract,
    inlinedAgents.text ? `## Inlined Studio Context\n\n${inlinedAgents.text}` : "",
    `Skills: ${sortedSkills.map((s) => `\`${s}\``).join(", ")}`,
    inlinedSkills.text ? `## Inlined Lane Skills\n\n${inlinedSkills.text}` : "",
    repoMap,
    taskInstructions,
    imageSection,
    "## GitHub Thread Context",
    transcript,
    includeLatestTrigger ? `\n## Latest Trigger Message\n${trimmedTrigger}` : ""
  ]
    .filter(Boolean)
    .join("\n\n");
}

export function buildResumePrompt({
  mode,
  skillName = "",
  buildTarget = "",
  bankKind = "",
  issue = {},
  attachmentPaths = [],
  triggerBody = "",
  existingBranchFiles = [],
  repoDir = null,
  loadedSkills = [],
  lastMode = ""
}) {
  const requiredSkills = resolveSkillPaths({
    mode,
    skillName,
    buildTarget,
    triggerBody,
    existingBranchFiles,
    loadedSkills,
    issue
  });
  const loadedSet = new Set(loadedSkills);
  const deltaSkills = requiredSkills.filter((s) => !loadedSet.has(s)).sort();
  const inlinedDelta =
    deltaSkills.length > 0 ? inlineMarkdownFiles(repoDir, deltaSkills) : { text: "", inlinedPaths: [] };

  const repoMap = mode === "build" || mode === "build_sketch" || mode === "build_sequence" ? buildRepoMap(repoDir) : "";
  const sameMode = Boolean(lastMode && lastMode === mode);
  const taskInstructions = sameMode ? "" : buildTaskInstructions({ mode, bankKind, issue, existingBranchFiles });
  const imageSection = buildImageSection(attachmentPaths);

  const prompt = [
    "# Asobi Cloud Creative Agent — Resumed Session Turn",
    "You are resuming our existing conversation for this Issue/PR. Do NOT re-read `AGENTS.md`, shared references, or skills already loaded earlier in this session.",
    inlinedDelta.text ? `## Newly Loaded Skills for This Phase\n\n${inlinedDelta.text}` : "",
    repoMap,
    taskInstructions,
    imageSection,
    "## Latest User Message",
    String(triggerBody || "(continue with requested command)").trim()
  ]
    .filter(Boolean)
    .join("\n\n");

  return {
    prompt,
    newlyLoadedSkills: inlinedDelta.inlinedPaths
  };
}
