export function resolveSkillPaths({ mode, skillName, buildTarget, triggerBody }) {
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
  if (mode === "pr_iterate") {
    return [
      ".agents/skills/sketch-build/SKILL.md",
      ".agents/skills/sequence-build/SKILL.md",
      ".agents/skills/asobi/SKILL.md"
    ];
  }

  // Concept mode: pick sketch-grill vs sequence-grill if clearly indicated, else studio-ideas + sketch-grill
  const lower = String(triggerBody ?? "").toLowerCase();
  if (lower.includes("sequence") || buildTarget === "sequence") {
    return [".agents/skills/sequence-grill/SKILL.md", ".agents/skills/studio-ideas/SKILL.md"];
  }
  return [".agents/skills/sketch-grill/SKILL.md", ".agents/skills/studio-ideas/SKILL.md"];
}

export function formatThreadTranscript(issue, comments = []) {
  const parts = [
    `### Issue / PR #${issue.number}: ${issue.title}`,
    `**Author:** @${issue.user?.login ?? "unknown"}`,
    issue.body ? issue.body.trim() : "(no body)"
  ];

  if (comments.length > 0) {
    parts.push("\n### Thread Comments");
    for (const c of comments) {
      parts.push(`\n**@${c.user?.login ?? "unknown"}** (${c.created_at ?? ""}):\n${String(c.body ?? "").trim()}`);
    }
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

export function buildAgentPrompt({
  mode,
  skillName = "",
  buildTarget = "",
  bankKind = "",
  issue,
  comments = [],
  attachmentPaths = [],
  triggerBody = "",
  existingBranchFiles = []
}) {
  const skills = resolveSkillPaths({ mode, skillName, buildTarget, triggerBody });
  const transcript = formatThreadTranscript(issue, comments);

  const imageSection = attachmentPaths.length > 0
    ? [
        "## Attached Reference Images",
        "Inspect these downloaded local image files directly when planning colors, composition, or motion:",
        ...attachmentPaths.map((p) => `- \`${p}\``)
      ].join("\n")
    : "";

  const headlessOverrides = [
    "## Headless Cloud Run Overrides (MANDATORY)",
    "- You are running headlessly inside a Cloud Run Job triggered from GitHub.",
    "- NEVER launch `bin/live`, `open`, `xdg-open`, or any browser preview server.",
    "- NEVER use interactive CLI UI tools like `ask_question` or wait for stdin.",
    "- NEVER run `git push`, `gh`, or post comments directly to GitHub — the outer Node worker handles git commits/pushes, PRs, GCS uploads, and posting comments.",
    "- NEVER run `bundle exec rake test` in Cloud Run — only lint the new/modified `.rb` files with `bin/rubocop <file(s)>` and verify the piece with `bundle exec bin/export <slug>`.",
    "- Always read `AGENTS.md` and the listed `.agents/skills/*/SKILL.md` file(s) before acting."
  ].join("\n");

  const uxContract = [
    "## Conversational UX Contract",
    "- Your final response MUST be clean, scannable GitHub-flavored Markdown.",
    "- Always end your final Markdown response with two sections:",
    "  1. `### What I did` — concise bullets of what you explored, decided, or changed.",
    "  2. `### Next steps / Options` — concrete options and exact slash commands the user can reply with next."
  ].join("\n");

  let taskInstructions = "";
  if (mode === "concept" || (mode === "skill" && !issue.pull_request)) {
    taskInstructions = [
      "## Task: Concept Brainstorming & Grilling (Read-Only Repo)",
      "- Do NOT create or modify repository files on a concept turn; only read existing files/skills as needed.",
      "- Follow the grill/idea skill to shape a clear creative direction (concept, palette, motion/structure, format: sketch vs sequence).",
      "- Ask at most 2–3 sharp, high-leverage clarifying questions (with a recommended answer for each) so the user can reply quickly.",
      "- In `### Next steps / Options`, include: answering the questions, `/bank` (to save the idea to `ideas/`), `/build sketch`, `/build sequence`, or `/fast`."
    ].join("\n");
  } else if (mode === "bank") {
    taskInstructions = [
      `## Task: Bank Concept to ideas/ (mode: ${bankKind || "auto"})`,
      "- Follow `.agents/skills/studio-ideas/SKILL.md` to write the finalized concept/seed markdown into `ideas/concepts/`, `ideas/sketches/`, or `ideas/sequences/` (matching the thread) and update `ideas/README.md`.",
      "- Do NOT build Ruby sketch or sequence code.",
      "- Keep changes clean and valid Markdown; output a brief summary of the files created/updated."
    ].join("\n");
  } else if (mode === "build_sketch") {
    taskInstructions = [
      "## Task: Build Sketch from Thread",
      "- Read `.agents/skills/sketch-build/SKILL.md` and `.agents/skills/asobi/SKILL.md`.",
      "- Determine the next sequential NN slug under `sketches/` (e.g. `sketches/<NN>-<slug>/`).",
      "- Write `sketches/<NN>-<slug>/SPEC.md` (with `# Title`, `- **Category**:`, `- **Created**:`, `- **Status**:`, `- **Canvas / Paper**:`, `## Concept`) and `sketches/<NN>-<slug>/sketch.rb`.",
      "- Run `bin/rubocop <changed .rb files>` (only on files you created/modified) and `bundle exec bin/export <slug>` and fix any issues until both pass (skip `rake test`).",
      "- Output a concise summary of the sketch created and verified."
    ].join("\n");
  } else if (mode === "build_sequence") {
    taskInstructions = [
      "## Task: Build Studio::Sequence from Thread",
      "- Read `.agents/skills/sequence-build/SKILL.md` and `.agents/skills/studio-sequences/SKILL.md`.",
      "- Determine the next sequential NN slug under `sequences/` (e.g. `sequences/<NN>-<slug>/`).",
      "- Write `sequences/<NN>-<slug>/SPEC.md`, `sequence.rb`, and its `scenes/` / `transitions/`.",
      "- Run `bin/rubocop <changed .rb files>` (only on files you created/modified) and `bundle exec bin/export <slug>` and fix any issues until both pass (skip `rake test`).",
      "- Output a concise summary of the sequence created and verified."
    ].join("\n");
  } else {
    const changedHint = existingBranchFiles.length > 0
      ? `Existing branch changes:\n${existingBranchFiles.map((f) => `- \`${f}\``).join("\n")}`
      : "";
    taskInstructions = [
      "## Task: Iterate on Existing Sketch or Sequence PR",
      changedHint,
      "- Apply the user's latest feedback to the sketch/sequence and update its `SPEC.md` if needed.",
      "- Run `bin/rubocop <changed .rb files>` (only on files you created/modified) and `bundle exec bin/export <slug>` and fix any issues until both pass (skip `rake test`).",
      "- Output a concise summary of the edits and verification results."
    ].filter(Boolean).join("\n");
  }

  return [
    "# Asobi Cloud Creative Agent Invocation",
    `Skills to read first: ${skills.map((s) => `\`${s}\``).join(", ")}`,
    headlessOverrides,
    uxContract,
    taskInstructions,
    imageSection,
    "## GitHub Thread Context",
    transcript,
    triggerBody ? `\n## Latest Trigger Message\n${triggerBody}` : ""
  ]
    .filter(Boolean)
    .join("\n\n");
}
