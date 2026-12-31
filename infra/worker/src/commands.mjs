import { parseSlashCommands } from "../../shared/commands.mjs";

export { parseSlashCommands };

/**
 * Resolves the Gemini model name from job type, explicit override, and env defaults.
 *
 * @param {{ jobType: string, modelOverride?: string | null, env?: NodeJS.ProcessEnv | Record<string, string | undefined> }} params
 * @returns {string}
 */
export function resolveModel({ jobType, modelOverride, env = process.env }) {
  const override = String(modelOverride ?? "").trim();
  if (override === "fast") {
    return env.FAST_MODEL || "gemini-4-hydrogen";
  }
  if (override === "neon") {
    return env.NEON_MODEL || "gemini-4-neon";
  }
  if (override) {
    return override;
  }
  if (jobType === "build") {
    return env.BUILD_MODEL || "gemini-4-helium";
  }
  return env.CONCEPT_MODEL || "gemini-4-helium";
}
