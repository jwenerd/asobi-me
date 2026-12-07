import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { Storage } from "@google-cloud/storage";

import { downloadDirectory, uploadDirectory, uploadFile } from "./gcs.mjs";

export function resolveSessionKey({ issueNumber = null, prNumber = null, prHeadRef = "", prBody = "" } = {}) {
  if (prNumber) {
    const branchMatch = String(prHeadRef ?? "").match(/^agent\/(?:bank-)?issue-(\d+)$/);
    if (branchMatch) return `issue-${branchMatch[1]}`;

    const closesMatch = String(prBody ?? "").match(/\bCloses\s+#(\d+)\b/i);
    if (closesMatch) return `issue-${closesMatch[1]}`;

    return `pr-${prNumber}`;
  }
  return `issue-${issueNumber}`;
}

export function getGeminiTmpDir(homeDir = os.homedir()) {
  return path.join(homeDir, ".gemini", "tmp");
}

export function hasGeminiChatFiles(geminiTmpDir) {
  if (!fs.existsSync(geminiTmpDir)) return false;

  const stack = [geminiTmpDir];
  while (stack.length > 0) {
    const dir = stack.pop();
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) {
        if (dir === geminiTmpDir && entry.name === "bin") continue;
        stack.push(full);
      } else if (entry.isFile()) {
        const parentName = path.basename(dir);
        if (parentName === "chats" && /\.jsonl?$/i.test(entry.name)) {
          return true;
        }
      }
    }
  }
  return false;
}

export function clearLocalGeminiSessions(geminiTmpDir = getGeminiTmpDir()) {
  fs.rmSync(geminiTmpDir, { recursive: true, force: true });
  const projectsPath = path.join(path.dirname(geminiTmpDir), "projects.json");
  fs.rmSync(projectsPath, { force: true });
}

export async function downloadSession({
  bucketName,
  sessionKey,
  geminiTmpDir = getGeminiTmpDir(),
  storage = new Storage()
}) {
  if (!bucketName || !sessionKey) {
    return { resumedAvailable: false, meta: null, downloadedCount: 0 };
  }

  clearLocalGeminiSessions(geminiTmpDir);
  const basePrefix = `sessions/${sessionKey}`;

  let meta = null;
  try {
    const [metaBytes] = await storage.bucket(bucketName).file(`${basePrefix}/meta.json`).download();
    meta = JSON.parse(metaBytes.toString("utf8"));
  } catch {
    meta = null;
  }

  let extraCount = 0;
  const projectsPath = path.join(path.dirname(geminiTmpDir), "projects.json");
  try {
    fs.mkdirSync(path.dirname(projectsPath), { recursive: true });
    await storage.bucket(bucketName).file(`${basePrefix}/projects.json`).download({ destination: projectsPath });
    extraCount += 1;
  } catch {
    // Optional; older sessions or fresh runs may not have projects.json
  }

  const { downloaded } = await downloadDirectory({
    bucketName,
    prefix: `${basePrefix}/gemini-tmp`,
    localDir: geminiTmpDir,
    storage
  });

  return {
    resumedAvailable: hasGeminiChatFiles(geminiTmpDir),
    meta,
    downloadedCount: downloaded.length + extraCount
  };
}

export async function uploadSession({
  bucketName,
  sessionKey,
  geminiTmpDir = getGeminiTmpDir(),
  meta = {},
  storage = new Storage()
}) {
  if (!bucketName || !sessionKey) {
    return { uploadedCount: 0 };
  }

  const basePrefix = `sessions/${sessionKey}`;
  let uploadedCount = 0;

  if (fs.existsSync(geminiTmpDir) && hasGeminiChatFiles(geminiTmpDir)) {
    const res = await uploadDirectory({
      bucketName,
      localDir: geminiTmpDir,
      prefix: `${basePrefix}/gemini-tmp`,
      excludeTopDirs: ["bin"],
      storage
    });
    uploadedCount += res.uploaded.length;
  }

  const projectsPath = path.join(path.dirname(geminiTmpDir), "projects.json");
  if (fs.existsSync(projectsPath)) {
    await uploadFile({
      bucketName,
      localPath: projectsPath,
      objectPath: `${basePrefix}/projects.json`,
      storage
    });
    uploadedCount += 1;
  }

  const tmpMetaDir = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-session-meta-"));
  try {
    const metaPath = path.join(tmpMetaDir, "meta.json");
    fs.writeFileSync(metaPath, JSON.stringify({ ...meta, updatedAt: new Date().toISOString() }, null, 2));
    await uploadFile({
      bucketName,
      localPath: metaPath,
      objectPath: `${basePrefix}/meta.json`,
      storage
    });
    uploadedCount += 1;
  } finally {
    fs.rmSync(tmpMetaDir, { recursive: true, force: true });
  }

  return { uploadedCount };
}
