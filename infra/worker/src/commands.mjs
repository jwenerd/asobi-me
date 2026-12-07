const VALID_SKILLS = /^[a-z0-9][a-z0-9-]*$/;

export function parseSlashCommands(body) {
  const lines = String(body ?? "").split(/\r?\n/);
  let command = null;
  let buildTarget = null;
  let bankKind = null;
  let skillName = null;
  let modelOverride = null;
  let resetSession = false;
  const remainingLines = [];

  let inLeadingCommands = true;
  for (const line of lines) {
    const trimmed = line.trim();
    if (inLeadingCommands && trimmed === "") {
      continue;
    }

    if (inLeadingCommands && trimmed.startsWith("/")) {
      const tokens = trimmed.split(/\s+/);
      const head = tokens[0].toLowerCase();

      if (head === "/fast") {
        modelOverride = "fast";
        continue;
      }
      if (head === "/fresh") {
        resetSession = true;
        continue;
      }
      if (head === "/model" && tokens[1]) {
        modelOverride = tokens[1];
        continue;
      }
      if (head === "/bank" && !command) {
        command = "bank";
        const arg = tokens[1]?.toLowerCase();
        if (arg === "concept" || arg === "sketch" || arg === "sequence") {
          bankKind = arg;
        }
        continue;
      }
      if (head === "/build" && !command) {
        const arg = tokens[1]?.toLowerCase();
        if (arg === "sketch" || arg === "sequence") {
          command = "build";
          buildTarget = arg;
          continue;
        }
      }
      if (head === "/skill" && tokens[1] && !command) {
        const candidate = tokens[1].toLowerCase();
        if (VALID_SKILLS.test(candidate)) {
          command = "skill";
          skillName = candidate;
          continue;
        }
      }
      if (head === "/preview" && !command) {
        command = "preview";
        continue;
      }
    }

    inLeadingCommands = false;
    remainingLines.push(line);
  }

  return {
    command,
    buildTarget,
    bankKind,
    skillName,
    modelOverride,
    resetSession,
    promptText: remainingLines.join("\n").trim()
  };
}

export function resolveModel({ jobType, modelOverride, env = process.env }) {
  const override = String(modelOverride ?? "").trim();
  if (override === "fast") {
    return env.FAST_MODEL || "gemini-4-hydrogen";
  }
  if (override) {
    return override;
  }
  if (jobType === "build") {
    return env.BUILD_MODEL || "gemini-4-neon";
  }
  return env.CONCEPT_MODEL || "gemini-4-neon";
}
