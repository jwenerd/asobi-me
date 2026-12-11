const VALID_SKILLS = /^[a-z0-9][a-z0-9-]*$/;

/**
 * @typedef {object} ParsedSlashCommands
 * @property {string | null} command
 * @property {"sketch" | "sequence" | null} buildTarget
 * @property {"concept" | "sketch" | "sequence" | null} bankKind
 * @property {string | null} skillName
 * @property {string | null} modelOverride
 * @property {boolean} resetSession
 * @property {string} promptText
 */

/**
 * Parses leading slash commands from an Issue/PR comment body.
 * Supports combining `/fast`, `/fresh`, or `/model <name>` with another command or normal prose.
 *
 * @param {string | null | undefined} body
 * @returns {ParsedSlashCommands}
 */
export function parseSlashCommands(body) {
  const lines = String(body ?? "").split(/\r?\n/);
  /** @type {string | null} */
  let command = null;
  /** @type {"sketch" | "sequence" | null} */
  let buildTarget = null;
  /** @type {"concept" | "sketch" | "sequence" | null} */
  let bankKind = null;
  /** @type {string | null} */
  let skillName = null;
  /** @type {string | null} */
  let modelOverride = null;
  let resetSession = false;
  /** @type {string[]} */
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
        command = "build";
        const arg = tokens[1]?.toLowerCase();
        if (arg === "sketch" || arg === "sequence") {
          buildTarget = arg;
          const rest = trimmed.replace(/^\/build\s+(?:sketch|sequence)\b[ \t]*/i, "").trim();
          if (rest) {
            inLeadingCommands = false;
            remainingLines.push(rest);
          }
        } else {
          const rest = trimmed.replace(/^\/build\b[ \t]*/i, "").trim();
          if (rest) {
            inLeadingCommands = false;
            remainingLines.push(rest);
          }
        }
        continue;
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
