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
 * Supports combining `/fast`, `/fresh`, or `/model <name>` with another command or normal prose,
 * either across separate leading lines or on the same line.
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
    if (!inLeadingCommands) {
      remainingLines.push(line);
      continue;
    }

    let rest = line.trim();
    if (rest === "") {
      continue;
    }

    while (rest.startsWith("/")) {
      const tokenMatch = rest.match(/^(\/\S+)(?:\s+([\s\S]*))?$/);
      if (!tokenMatch) break;

      const head = tokenMatch[1].toLowerCase();
      const afterHead = (tokenMatch[2] ?? "").trim();

      if (head === "/fast") {
        modelOverride = "fast";
        rest = afterHead;
        continue;
      }
      if (head === "/fresh") {
        resetSession = true;
        rest = afterHead;
        continue;
      }
      if (head === "/model") {
        const argMatch = afterHead.match(/^(\S+)(?:\s+([\s\S]*))?$/);
        if (!argMatch || argMatch[1].startsWith("/")) break;
        modelOverride = argMatch[1];
        rest = (argMatch[2] ?? "").trim();
        continue;
      }
      if (head === "/bank" && !command) {
        command = "bank";
        const argMatch = afterHead.match(/^(concept|sketch|sequence)(?=\s|$)(?:\s+([\s\S]*))?$/i);
        if (argMatch) {
          bankKind = /** @type {"concept" | "sketch" | "sequence"} */ (argMatch[1].toLowerCase());
          rest = (argMatch[2] ?? "").trim();
        } else {
          rest = afterHead;
        }
        continue;
      }
      if (head === "/build" && !command) {
        command = "build";
        const argMatch = afterHead.match(/^(sketch|sequence)(?=\s|$)(?:\s+([\s\S]*))?$/i);
        if (argMatch) {
          buildTarget = /** @type {"sketch" | "sequence"} */ (argMatch[1].toLowerCase());
          rest = (argMatch[2] ?? "").trim();
        } else {
          rest = afterHead;
        }
        continue;
      }
      if (head === "/skill" && !command) {
        const argMatch = afterHead.match(/^(\S+)(?:\s+([\s\S]*))?$/);
        const candidate = argMatch?.[1]?.toLowerCase() ?? "";
        if (!candidate || !VALID_SKILLS.test(candidate)) break;
        command = "skill";
        skillName = candidate;
        rest = (argMatch?.[2] ?? "").trim();
        continue;
      }
      if (head === "/preview" && !command) {
        command = "preview";
        rest = afterHead;
        continue;
      }

      break;
    }

    if (rest) {
      inLeadingCommands = false;
      remainingLines.push(rest);
    }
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
