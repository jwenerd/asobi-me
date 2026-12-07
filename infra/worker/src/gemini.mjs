import { spawn } from "node:child_process";

import { buildAgentPrompt, buildResumePrompt, resolveSkillPaths } from "./prompts.mjs";
import {
  clearLocalGeminiSessions,
  downloadSession,
  uploadSession
} from "./sessions.mjs";
import { createGeminiStreamParser } from "./status.mjs";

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

export async function invokeGemini({
  prompt,
  model,
  cwd,
  attachmentDirs = [],
  tracker = null,
  resume = false,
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
    let resultError = null;

    const parser = createGeminiStreamParser({
      onEvent: (ev) => {
        if (ev.type === "tool_use") {
          assistantParts.length = 0;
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
          }
          assistantParts.push(ev.content);
        } else if (ev.type === "result" && ev.status === "error" && ev.error?.message) {
          resultError = ev.error.message;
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
      const streamedText = assistantParts.join("").trim();
      resolve(streamedText || parseGeminiOutput(rawStdout));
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

  const requiredSkills = resolveSkillPaths({ mode, skillName, buildTarget, triggerBody, existingBranchFiles });
  let usedResume = false;
  let output = "";

  if (resumedAvailable) {
    await tracker?.startStep(`Running Gemini (${model} · resumed)`);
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
      loadedSkills: meta?.loadedSkills ?? []
    });
    try {
      output = await invokeGeminiFn({
        prompt: deltaPrompt,
        model,
        cwd: repoDir,
        attachmentDirs,
        tracker,
        resume: true
      });
      usedResume = true;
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
      repoDir
    });
    output = await invokeGeminiFn({
      prompt: fullPrompt,
      model,
      cwd: repoDir,
      attachmentDirs,
      tracker,
      resume: false
    });
  }

  if (sessionsBucket && sessionKey) {
    const priorSkills = usedResume && Array.isArray(meta?.loadedSkills) ? meta.loadedSkills : [];
    const loadedSkills = [...new Set([...priorSkills, ...requiredSkills])].sort();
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
