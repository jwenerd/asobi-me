import { spawn } from "node:child_process";

import { buildAgentPrompt, buildResumePrompt, resolveSkillPaths } from "./prompts.mjs";
import {
  clearLocalGeminiSessions,
  downloadSession,
  uploadSession
} from "./sessions.mjs";
import { createGeminiStreamParser } from "./status.mjs";

const STATUS_TAG_RE = /<status>([^<\n]{1,120})<\/status>/gi;

export function extractStatusTags(text) {
  const raw = String(text ?? "");
  const tags = [];
  let match;
  STATUS_TAG_RE.lastIndex = 0;
  while ((match = STATUS_TAG_RE.exec(raw)) !== null) {
    const clean = match[1].replace(/\s+/g, " ").trim();
    if (clean) tags.push(clean);
  }
  return tags;
}

export function stripStatusTags(text) {
  return String(text ?? "")
    .replace(/[ \t]*<status>[^<\n]{1,120}<\/status>[ \t]*(?:\r?\n)?/gi, "")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

export function parseGeminiOutput(rawStdout) {
  const trimmed = String(rawStdout ?? "").trim();
  if (!trimmed) return "";
  try {
    const parsed = JSON.parse(trimmed);
    if (typeof parsed?.response === "string") return parsed.response.trim();
  } catch {
    const lastBrace = trimmed.lastIndexOf("\n{");
    if (lastBrace !== -1) {
      try {
        const parsed = JSON.parse(trimmed.slice(lastBrace + 1));
        if (typeof parsed?.response === "string") return parsed.response.trim();
      } catch {
        // Fall back to raw output
      }
    }
  }
  return trimmed;
}

export function extractGeminiStats(stats) {
  if (!stats || typeof stats !== "object") return null;

  const pickNum = (...candidates) => {
    for (const val of candidates) {
      if (typeof val === "number" && Number.isFinite(val)) return val;
    }
    return null;
  };

  const out = {};
  const inputTokens = pickNum(stats.input_tokens, stats.inputTokens, stats.input);
  const cachedTokens = pickNum(stats.cached, stats.cached_tokens, stats.cachedTokens);
  const outputTokens = pickNum(stats.output_tokens, stats.outputTokens, stats.output);
  const totalTokens = pickNum(stats.total_tokens, stats.totalTokens);
  const durationMs = pickNum(stats.duration_ms, stats.durationMs);

  if (inputTokens != null) out.inputTokens = inputTokens;
  if (cachedTokens != null) out.cachedTokens = cachedTokens;
  if (outputTokens != null) out.outputTokens = outputTokens;
  if (totalTokens != null) out.totalTokens = totalTokens;
  if (durationMs != null) out.durationMs = durationMs;

  return Object.keys(out).length > 0 ? out : null;
}

export async function invokeGemini({
  prompt,
  model,
  cwd,
  attachmentDirs = [],
  tracker = null,
  resume = false,
  onStats = null,
  spawnImpl = spawn
}) {
  const args = [
    ...(resume ? ["--resume", "latest"] : []),
    "-p",
    prompt,
    "--model",
    model,
    "--skip-trust",
    "--approval-mode",
    "yolo",
    "--output-format",
    "stream-json"
  ];
  for (const dir of attachmentDirs) {
    args.push("--include-directories", dir);
  }

  return new Promise((resolve, reject) => {
    const child = spawnImpl("gemini", args, {
      cwd,
      env: process.env,
      stdio: ["ignore", "pipe", "pipe"]
    });

    const rawStdoutChunks = [];
    const stderrChunks = [];
    const assistantParts = [];
    let emittedStatusCount = 0;
    let resultError = null;

    const parser = createGeminiStreamParser({
      onEvent: (ev) => {
        if (ev.type === "tool_use") {
          assistantParts.length = 0;
          emittedStatusCount = 0;
          tracker?.recordToolUse({
            toolId: ev.tool_id,
            toolName: ev.tool_name,
            parameters: ev.parameters
          });
        } else if (ev.type === "tool_result") {
          tracker?.recordToolResult({
            toolId: ev.tool_id,
            status: ev.status
          });
        } else if (ev.type === "message" && ev.role === "assistant" && typeof ev.content === "string") {
          if (ev.delta === false) {
            assistantParts.length = 0;
            emittedStatusCount = 0;
          }
          assistantParts.push(ev.content);
          const tags = extractStatusTags(assistantParts.join(""));
          while (emittedStatusCount < tags.length) {
            tracker?.setStatus?.(tags[emittedStatusCount], { source: "agent" });
            emittedStatusCount += 1;
          }
        } else if (ev.type === "result") {
          if (ev.status === "error" && ev.error?.message) {
            resultError = ev.error.message;
          }
          if (ev.stats) {
            const parsedStats = extractGeminiStats(ev.stats);
            if (parsedStats) onStats?.(parsedStats);
          }
        }
      }
    });

    child.stdout.on("data", (chunk) => {
      rawStdoutChunks.push(chunk);
      parser.push(chunk.toString("utf8"));
    });
    child.stderr.on("data", (chunk) => stderrChunks.push(chunk));
    child.on("error", reject);
    child.on("close", (code) => {
      parser.flush();
      const rawStdout = Buffer.concat(rawStdoutChunks).toString("utf8");
      const stderr = Buffer.concat(stderrChunks).toString("utf8");
      if (code !== 0) {
        reject(new Error(`gemini failed (${code}):\n${resultError || stderr || rawStdout}`));
        return;
      }
      const streamedText = stripStatusTags(assistantParts.join(""));
      resolve(streamedText || stripStatusTags(parseGeminiOutput(rawStdout)));
    });
  });
}

export async function runGeminiWithSession({
  sessionsBucket,
  sessionKey,
  resetSession = false,
  mode,
  skillName = "",
  buildTarget = "",
  bankKind = "",
  issue,
  comments = [],
  loadComments = null,
  attachmentPaths = [],
  triggerBody = "",
  triggerCommentId = null,
  statusCommentId = null,
  existingBranchFiles = [],
  repoDir,
  model,
  attachmentDirs = [],
  tracker = null,
  deps = {}
}) {
  const {
    downloadSession: downloadSessionFn = downloadSession,
    uploadSession: uploadSessionFn = uploadSession,
    clearLocalGeminiSessions: clearSessionsFn = clearLocalGeminiSessions,
    invokeGemini: invokeGeminiFn = invokeGemini
  } = deps;

  let resumedAvailable = false;
  let meta = null;

  if (sessionsBucket && sessionKey && !resetSession) {
    try {
      const downloaded = await downloadSessionFn({ bucketName: sessionsBucket, sessionKey });
      resumedAvailable = downloaded.resumedAvailable;
      meta = downloaded.meta;
      if (resumedAvailable) {
        console.log(`Restored Gemini session "${sessionKey}" (${downloaded.downloadedCount} files, prior turns: ${meta?.turnCount ?? "?"}).`);
      }
    } catch (err) {
      console.warn(`Non-fatal error downloading session "${sessionKey}", starting fresh:`, err.message);
      clearSessionsFn();
    }
  } else if (resetSession) {
    clearSessionsFn();
  }

  let usedResume = false;
  let output = "";
  let promptChars = 0;
  let turnStats = null;
  let executedSkills = [];

  if (resumedAvailable) {
    await tracker?.startStep(`Running Gemini (${model} · resumed)`);
    const loadedSkills = Array.isArray(meta?.loadedSkills) ? meta.loadedSkills : [];
    const { prompt: deltaPrompt } = buildResumePrompt({
      mode,
      skillName,
      buildTarget,
      bankKind,
      issue,
      attachmentPaths,
      triggerBody,
      existingBranchFiles,
      repoDir,
      loadedSkills,
      lastMode: meta?.lastMode ?? ""
    });
    try {
      promptChars = deltaPrompt.length;
      turnStats = null;
      output = await invokeGeminiFn({
        prompt: deltaPrompt,
        model,
        cwd: repoDir,
        attachmentDirs,
        tracker,
        resume: true,
        onStats: (s) => {
          turnStats = s;
        }
      });
      usedResume = true;
      executedSkills = resolveSkillPaths({
        mode,
        skillName,
        buildTarget,
        triggerBody,
        existingBranchFiles,
        loadedSkills,
        issue
      });
    } catch (err) {
      console.warn(`Gemini --resume failed for "${sessionKey}", falling back to fresh session:`, err.message);
      clearSessionsFn();
      await tracker?.startStep(`Running Gemini (${model} · fresh fallback)`);
    }
  } else {
    await tracker?.startStep(`Running Gemini (${model})`);
  }

  if (!usedResume) {
    const resolvedComments = typeof loadComments === "function" ? await loadComments() : comments;
    const fullPrompt = buildAgentPrompt({
      mode,
      skillName,
      buildTarget,
      bankKind,
      issue,
      comments: resolvedComments,
      attachmentPaths,
      triggerBody,
      existingBranchFiles,
      repoDir,
      triggerCommentId,
      statusCommentId
    });
    promptChars = fullPrompt.length;
    turnStats = null;
    output = await invokeGeminiFn({
      prompt: fullPrompt,
      model,
      cwd: repoDir,
      attachmentDirs,
      tracker,
      resume: false,
      onStats: (s) => {
        turnStats = s;
      }
    });
    executedSkills = resolveSkillPaths({
      mode,
      skillName,
      buildTarget,
      triggerBody,
      existingBranchFiles,
      issue
    });
  }

  const statsParts = [
    `session="${sessionKey || "none"}"`,
    `mode="${mode}"`,
    `resumed=${usedResume}`,
    `model="${model}"`,
    `promptChars=${promptChars}`
  ];
  if (turnStats?.inputTokens != null) statsParts.push(`inputTokens=${turnStats.inputTokens}`);
  if (turnStats?.cachedTokens != null) statsParts.push(`cachedTokens=${turnStats.cachedTokens}`);
  if (turnStats?.outputTokens != null) statsParts.push(`outputTokens=${turnStats.outputTokens}`);
  if (turnStats?.durationMs != null) statsParts.push(`durationMs=${turnStats.durationMs}`);
  console.log(`Gemini turn stats: ${statsParts.join(" ")}`);

  if (sessionsBucket && sessionKey) {
    const priorSkills = usedResume && Array.isArray(meta?.loadedSkills) ? meta.loadedSkills : [];
    const loadedSkills = [...new Set([...priorSkills, ...executedSkills])].sort();
    const turnCount = (usedResume ? Number(meta?.turnCount || 0) : 0) + 1;
    try {
      const uploaded = await uploadSessionFn({
        bucketName: sessionsBucket,
        sessionKey,
        meta: {
          loadedSkills,
          lastMode: mode,
          lastModel: model,
          turnCount
        }
      });
      console.log(`Saved Gemini session "${sessionKey}" (${uploaded.uploadedCount} files, turn ${turnCount}).`);
    } catch (err) {
      console.warn(`Non-fatal error uploading session "${sessionKey}":`, err.message);
    }
  }

  return output;
}
