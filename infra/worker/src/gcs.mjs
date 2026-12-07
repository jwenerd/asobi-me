import fs from "node:fs";
import path from "node:path";
import { Storage } from "@google-cloud/storage";

const CONTENT_TYPES = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".mjs": "application/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".svg": "image/svg+xml",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".mp4": "video/mp4",
  ".webm": "video/webm"
};

export function contentTypeFor(filePath) {
  const ext = path.extname(filePath).toLowerCase();
  return CONTENT_TYPES[ext] || "application/octet-stream";
}

function walkFiles(dir, { excludeTopDirs = [] } = {}) {
  const results = [];
  const excluded = new Set(excludeTopDirs);
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (excluded.has(entry.name)) continue;
    const fullPath = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      results.push(...walkFiles(fullPath));
    } else if (entry.isFile()) {
      results.push(fullPath);
    }
  }
  return results;
}

export function publicGcsUrl(bucketName, objectPath) {
  return `https://storage.googleapis.com/${bucketName}/${objectPath}`;
}

export async function uploadFile({ bucketName, localPath, objectPath, storage = new Storage() }) {
  const bucket = storage.bucket(bucketName);
  await bucket.upload(localPath, {
    destination: objectPath,
    metadata: {
      contentType: contentTypeFor(localPath),
      cacheControl: "no-cache, max-age=0"
    }
  });
  return publicGcsUrl(bucketName, objectPath);
}

export async function uploadDirectory({
  bucketName,
  localDir,
  prefix,
  excludeTopDirs = [],
  storage = new Storage()
}) {
  const cleanPrefix = prefix.replace(/^\/+|\/+$/g, "");
  const files = walkFiles(localDir, { excludeTopDirs });
  const uploaded = [];

  for (const localPath of files) {
    const rel = path.relative(localDir, localPath).split(path.sep).join("/");
    const objectPath = `${cleanPrefix}/${rel}`;
    const url = await uploadFile({ bucketName, localPath, objectPath, storage });
    uploaded.push({ rel, objectPath, url });
  }

  return {
    uploaded,
    indexUrl: publicGcsUrl(bucketName, `${cleanPrefix}/index.html`)
  };
}

export async function downloadDirectory({ bucketName, prefix, localDir, storage = new Storage() }) {
  const cleanPrefix = prefix.replace(/^\/+|\/+$/g, "");
  const listPrefix = cleanPrefix ? `${cleanPrefix}/` : "";
  const bucket = storage.bucket(bucketName);
  const [files] = await bucket.getFiles({ prefix: listPrefix });
  const downloaded = [];

  for (const file of files) {
    if (file.name.endsWith("/")) continue;
    const rel = listPrefix ? file.name.slice(listPrefix.length) : file.name;
    if (!rel || rel.includes("..")) continue;
    const localPath = path.join(localDir, ...rel.split("/"));
    fs.mkdirSync(path.dirname(localPath), { recursive: true });
    await file.download({ destination: localPath });
    downloaded.push({ rel, objectPath: file.name, localPath });
  }

  return { downloaded };
}
