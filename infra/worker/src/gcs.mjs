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

let defaultStorageInstance = null;

export function getDefaultStorage() {
  if (!defaultStorageInstance) {
    defaultStorageInstance = new Storage();
  }
  return defaultStorageInstance;
}

async function mapWithConcurrency(items, limit, fn) {
  const results = new Array(items.length);
  let nextIndex = 0;

  async function worker() {
    while (nextIndex < items.length) {
      const idx = nextIndex;
      nextIndex += 1;
      results[idx] = await fn(items[idx], idx);
    }
  }

  const workers = Array.from({ length: Math.min(limit, items.length) }, () => worker());
  await Promise.all(workers);
  return results;
}

export function publicGcsUrl(bucketName, objectPath) {
  return `https://storage.googleapis.com/${bucketName}/${objectPath}`;
}

export async function uploadFile({
  bucketName,
  localPath,
  objectPath,
  cacheControl = "no-cache, max-age=0",
  contentDisposition = undefined,
  contentType = contentTypeFor(localPath),
  storage = getDefaultStorage()
}) {
  const bucket = storage.bucket(bucketName);
  const metadata = {
    contentType,
    cacheControl
  };
  if (contentDisposition) {
    metadata.contentDisposition = contentDisposition;
  }
  await bucket.upload(localPath, {
    destination: objectPath,
    metadata
  });
  return publicGcsUrl(bucketName, objectPath);
}

export async function uploadDirectory({
  bucketName,
  localDir,
  prefix,
  excludeTopDirs = [],
  concurrency = 6,
  storage = getDefaultStorage()
}) {
  const cleanPrefix = prefix.replace(/^\/+|\/+$/g, "");
  const files = walkFiles(localDir, { excludeTopDirs });

  const uploaded = await mapWithConcurrency(files, concurrency, async (localPath) => {
    const rel = path.relative(localDir, localPath).split(path.sep).join("/");
    const objectPath = `${cleanPrefix}/${rel}`;
    const url = await uploadFile({ bucketName, localPath, objectPath, storage });
    return { rel, objectPath, url };
  });

  return {
    uploaded,
    indexUrl: publicGcsUrl(bucketName, `${cleanPrefix}/index.html`)
  };
}

export async function downloadDirectory({
  bucketName,
  prefix,
  localDir,
  concurrency = 6,
  storage = getDefaultStorage()
}) {
  const cleanPrefix = prefix.replace(/^\/+|\/+$/g, "");
  const listPrefix = cleanPrefix ? `${cleanPrefix}/` : "";
  const bucket = storage.bucket(bucketName);
  const [files] = await bucket.getFiles({ prefix: listPrefix });

  const targets = [];
  for (const file of files) {
    if (file.name.endsWith("/")) continue;
    const rel = listPrefix ? file.name.slice(listPrefix.length) : file.name;
    if (!rel || rel.includes("..")) continue;
    targets.push({ file, rel, localPath: path.join(localDir, ...rel.split("/")) });
  }

  const downloaded = await mapWithConcurrency(targets, concurrency, async ({ file, rel, localPath }) => {
    fs.mkdirSync(path.dirname(localPath), { recursive: true });
    await file.download({ destination: localPath });
    return { rel, objectPath: file.name, localPath };
  });

  return { downloaded };
}

function isNotFoundError(err) {
  return err?.code === 404 || err?.status === 404 || /\b404\b/.test(String(err?.message ?? ""));
}

function isPreconditionFailedError(err) {
  return err?.code === 412 || err?.status === 412 || /\b412\b/.test(String(err?.message ?? ""));
}

export async function downloadJsonIfExists({ bucketName, objectPath, storage = getDefaultStorage() }) {
  const file = storage.bucket(bucketName).file(objectPath);
  try {
    const [contents] = await file.download();
    return JSON.parse(contents.toString("utf8"));
  } catch (err) {
    if (isNotFoundError(err)) return null;
    throw err;
  }
}

export async function downloadJsonWithGeneration({ bucketName, objectPath, storage = getDefaultStorage() }) {
  const file = storage.bucket(bucketName).file(objectPath);
  try {
    const [metadata] = await file.getMetadata();
    const [contents] = await file.download();
    return {
      data: JSON.parse(contents.toString("utf8")),
      generation: Number(metadata?.generation ?? 0)
    };
  } catch (err) {
    if (isNotFoundError(err)) {
      return { data: null, generation: 0 };
    }
    throw err;
  }
}

/**
 * Atomically reads, mutates, and writes a JSON object in GCS using `ifGenerationMatch` CAS.
 *
 * @param {{
 *   bucketName: string,
 *   objectPath: string,
 *   mutate: (current: any) => any | Promise<any>,
 *   cacheControl?: string,
 *   maxRetries?: number,
 *   storage?: any
 * }} options
 */
export async function updateJsonAtomic({
  bucketName,
  objectPath,
  mutate,
  cacheControl = "public, max-age=60",
  maxRetries = 8,
  storage = getDefaultStorage()
}) {
  const file = storage.bucket(bucketName).file(objectPath);
  for (let attempt = 0; attempt < maxRetries; attempt += 1) {
    const { data, generation } = await downloadJsonWithGeneration({ bucketName, objectPath, storage });
    const nextData = await mutate(data);
    if (nextData === undefined) {
      return { updated: false, data };
    }

    const body = `${JSON.stringify(nextData, null, 2)}\n`;
    try {
      await file.save(body, {
        resumable: false,
        contentType: "application/json; charset=utf-8",
        preconditionOpts: { ifGenerationMatch: generation },
        metadata: {
          contentType: "application/json; charset=utf-8",
          cacheControl
        }
      });
      return { updated: true, data: nextData };
    } catch (err) {
      if (isPreconditionFailedError(err) && attempt < maxRetries - 1) {
        const delayMs = 50 + Math.floor(Math.random() * 150) * (attempt + 1);
        await new Promise((resolve) => setTimeout(resolve, delayMs));
        continue;
      }
      throw err;
    }
  }
  throw new Error(`Exceeded maxRetries (${maxRetries}) updating ${objectPath}`);
}

export async function uploadJson({
  bucketName,
  objectPath,
  data,
  cacheControl = "public, max-age=60",
  storage = getDefaultStorage()
}) {
  const file = storage.bucket(bucketName).file(objectPath);
  const body = `${JSON.stringify(data, null, 2)}\n`;
  await file.save(body, {
    resumable: false,
    contentType: "application/json; charset=utf-8",
    metadata: {
      contentType: "application/json; charset=utf-8",
      cacheControl
    }
  });
  return publicGcsUrl(bucketName, objectPath);
}

export async function objectExists({ bucketName, objectPath, storage = getDefaultStorage() }) {
  const file = storage.bucket(bucketName).file(objectPath);
  const [exists] = await file.exists();
  return Boolean(exists);
}

export async function deleteObjectIfExists({ bucketName, objectPath, storage = getDefaultStorage() }) {
  const file = storage.bucket(bucketName).file(objectPath);
  try {
    await file.delete({ ignoreNotFound: true });
    return true;
  } catch (err) {
    if (isNotFoundError(err)) return false;
    throw err;
  }
}
