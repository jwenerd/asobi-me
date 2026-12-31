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
 * Parses recognized slash commands from any standalone line in an Issue/PR comment or body,
 * ignoring Markdown fenced code blocks, HTML comments, and blockquotes.
 * Supports combining `/fast`, `/neon`, `/fresh`, or `/model <name>` with another command or normal prose,
 * either across separate lines or on the same line, while preserving surrounding prose in `promptText`.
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

  /** @type {string | null} */
  let fenceChar = null;
  let fenceLen = 0;
  let inHtmlComment = false;

  for (const line of lines) {
    const trimmed = line.trim();

    if (fenceChar !== null) {
      remainingLines.push(line);
      if (new RegExp(`^${fenceChar}{${fenceLen},}\\s*$`).test(trimmed)) {
        fenceChar = null;
        fenceLen = 0;
      }
      continue;
    }

    const fenceMatch = trimmed.match(/^(`{3,}|~{3,})/);
    if (fenceMatch) {
      fenceChar = fenceMatch[1][0];
      fenceLen = fenceMatch[1].length;
      remainingLines.push(line);
      continue;
    }

    if (inHtmlComment) {
      remainingLines.push(line);
      if (line.includes("-->")) {
        inHtmlComment = line.lastIndexOf("<!--") > line.lastIndexOf("-->");
      }
      continue;
    }

    if (trimmed.startsWith("<!--")) {
      remainingLines.push(line);
      if (line.lastIndexOf("<!--") > line.lastIndexOf("-->")) {
        inHtmlComment = true;
      }
      continue;
    }

    if (trimmed.startsWith(">")) {
      remainingLines.push(line);
      continue;
    }

    if (trimmed.startsWith("/")) {
      let rest = trimmed;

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
        if (head === "/neon") {
          modelOverride = "neon";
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

      const consumedAny = rest !== trimmed;
      if (consumedAny) {
        if (rest) {
          remainingLines.push(rest);
        }
      } else {
        remainingLines.push(line);
      }
      continue;
    }

    remainingLines.push(line);
    if (line.lastIndexOf("<!--") > line.lastIndexOf("-->")) {
      inHtmlComment = true;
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
