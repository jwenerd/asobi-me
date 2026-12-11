import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { Storage } from "@google-cloud/storage";

import {
  deleteObjectIfExists,
  downloadJsonIfExists,
  objectExists,
  publicGcsUrl,
  uploadFile,
  uploadJson
} from "./gcs.mjs";
import { runCmd } from "./git.mjs";
import { getInstallationToken } from "./github.mjs";

export const MANIFEST_OBJECT_PATH = "manifest.json";

export function emptyManifest() {
  return { version: 1, updated_at: null, items: {} };
}

export function mp4ObjectPath({ kind, slug, digest }) {
  return `mp4/${kind}/${slug}/${digest}.mp4`;
}

export function parseTargetFilter(rawFilter) {
  if (!rawFilter || !String(rawFilter).trim()) return null;
  const set = new Set(
    String(rawFilter)
      .split(",")
      .map((s) => s.trim())
      .filter(Boolean)
  );
  return set.size > 0 ? set : null;
}

export function matchesTargetFilter(target, filterSet) {
  if (!filterSet) return true;
  return filterSet.has(target.key) || filterSet.has(target.slug);
}

export async function partitionTargets({ targets, manifest, forceRender = false, checkObjectExists }) {
  const cached = [];
  const toRender = [];
  const items = manifest?.items ?? {};

  for (const target of targets) {
    if (forceRender) {
      toRender.push(target);
      continue;
    }

    const existing = items[target.key];
    if (!existing || existing.digest !== target.digest) {
      toRender.push(target);
      continue;
    }

    if (existing.status === "skipped") {
      cached.push(target);
      continue;
    }

    if (existing.status === "ready") {
      const expectedPath = existing.object_path || mp4ObjectPath(target);
      const exists = await checkObjectExists(expectedPath);
      if (exists) {
        cached.push(target);
        continue;
      }
    }

    toRender.push(target);
  }

  return { cached, toRender };
}

async function cloneMainRepo({ repoSlug, repoDir, appId, privateKeyPem, run }) {
  let cloneUrl = `https://github.com/${repoSlug}.git`;
  if (appId && privateKeyPem) {
    const token = await getInstallationToken({
      appId,
      privateKeyPem: privateKeyPem.replace(/\\n/g, "\n"),
      repoSlug
    });
    cloneUrl = `https://x-access-token:${token}@github.com/${repoSlug}.git`;
  }
  await run("git", ["clone", "--depth", "1", "--branch", "main", cloneUrl, repoDir]);
}

/**
 * @param {{
 *   env?: NodeJS.ProcessEnv | Record<string, string | undefined>,
 *   localRepoDir?: string,
 *   dryRun?: boolean,
 *   forceOverride?: boolean,
 *   targetFilterOverride?: string,
 *   run?: typeof runCmd,
 *   storageFactory?: () => any,
 *   gcs?: {
 *     downloadJsonIfExists: (...args: any[]) => Promise<any>,
 *     uploadJson: (...args: any[]) => Promise<any>,
 *     uploadFile: (...args: any[]) => Promise<any>,
 *     objectExists: (...args: any[]) => Promise<boolean>,
 *     deleteObjectIfExists: (...args: any[]) => Promise<boolean>
 *   },
 *   log?: (msg: string) => void
 * }} [options]
 */
export async function runRenderLoops({
  env = process.env,
  localRepoDir = "",
  dryRun = false,
  forceOverride = false,
  targetFilterOverride = "",
  run = runCmd,
  storageFactory = () => new Storage(),
  gcs = {
    downloadJsonIfExists,
    uploadJson,
    uploadFile,
    objectExists,
    deleteObjectIfExists
  },
  log = (msg) => console.log(msg)
} = {}) {
  const repoSlug = env.REPO_SLUG || "jwenerd/asobi-me";
  const bucketName = env.MEDIA_BUCKET || "";
  if (!dryRun && !bucketName) {
    throw new Error("Missing required environment variable: MEDIA_BUCKET");
  }

  const repeat = Number.parseInt(env.REPEAT || "2", 10) || 2;
  const crf = Number.parseInt(env.CRF || "18", 10) || 18;
  const concurrency = Math.max(1, Number.parseInt(env.CONCURRENCY || "2", 10) || 2);
  const forceRender = forceOverride || env.FORCE_RENDER === "1";
  const filterSet = parseTargetFilter(targetFilterOverride || env.TARGET_SLUGS);

  const storage = dryRun ? null : storageFactory();
  const workRoot = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-render-loops-"));
  const ownedRepoDir = path.join(workRoot, "repo");
  const outRoot = path.join(workRoot, "out");
  fs.mkdirSync(outRoot, { recursive: true });

  try {
    let repoDir;
    if (localRepoDir) {
      repoDir = path.resolve(localRepoDir);
    } else {
      await cloneMainRepo({
        repoSlug,
        repoDir: ownedRepoDir,
        appId: env.GITHUB_APP_ID,
        privateKeyPem: env.GITHUB_APP_PRIVATE_KEY,
        run
      });
      repoDir = ownedRepoDir;
    }

    const loadedManifest = dryRun
      ? null
      : await gcs.downloadJsonIfExists({
          bucketName,
          objectPath: MANIFEST_OBJECT_PATH,
          storage
        });
    const manifestHadRemote = loadedManifest !== null;
    const manifest =
      loadedManifest && typeof loadedManifest === "object"
        ? {
            version: loadedManifest.version ?? 1,
            updated_at: loadedManifest.updated_at ?? null,
            items: { ...(loadedManifest.items ?? {}) }
          }
        : emptyManifest();

    const listJson = await run(
      "bundle",
      ["exec", "bin/render-loop", "--list-json", "--repeat", String(repeat), "--crf", String(crf)],
      { cwd: repoDir, env }
    );
    const allTargets = JSON.parse(listJson);
    const selectedTargets = allTargets.filter((t) => matchesTargetFilter(t, filterSet));

    const { cached, toRender } = await partitionTargets({
      targets: selectedTargets,
      manifest,
      forceRender,
      checkObjectExists: dryRun
        ? async () => false
        : (objectPath) => gcs.objectExists({ bucketName, objectPath, storage })
    });

    if (dryRun) {
      const summary = {
        dryRun: true,
        repoDir,
        totalTargets: allTargets.length,
        selectedTargets: selectedTargets.length,
        cached: cached.map((t) => t.key),
        toRender: toRender.map((t) => t.key)
      };
      log(JSON.stringify(summary, null, 2));
      return summary;
    }

    let manifestDirty = !manifestHadRemote;
    let manifestQueue = Promise.resolve();
    const enqueueManifestUpdate = (mutator) => {
      const next = manifestQueue.then(async () => {
        mutator();
        manifest.updated_at = new Date().toISOString();
        await gcs.uploadJson({
          bucketName,
          objectPath: MANIFEST_OBJECT_PATH,
          data: manifest,
          cacheControl: "public, max-age=60",
          storage
        });
        manifestDirty = false;
      });
      manifestQueue = next.catch(() => {});
      return next;
    };

    const rendered = [];
    const skipped = [];
    const errors = [];
    let cursor = 0;

    async function workerLoop() {
      while (true) {
        const idx = cursor;
        cursor += 1;
        if (idx >= toRender.length) return;

        const target = toRender[idx];
        const tmpMp4 = path.join(outRoot, `${target.kind}-${target.slug}-${target.digest}.mp4`);

        try {
          const rawOut = await run(
            "bundle",
            [
              "exec",
              "bin/render-loop",
              "--render",
              target.key,
              "--out",
              tmpMp4,
              "--repeat",
              String(repeat),
              "--crf",
              String(crf)
            ],
            { cwd: repoDir, env }
          );
          const result = JSON.parse(rawOut.trim().split(/\r?\n/).pop());

          if (result.status === "skipped") {
            skipped.push({ key: target.key, reason: result.reason });
            await enqueueManifestUpdate(() => {
              manifest.items[target.key] = {
                status: "skipped",
                reason: result.reason,
                kind: target.kind,
                slug: target.slug,
                digest: result.digest ?? target.digest,
                checked_at: new Date().toISOString()
              };
            });
            continue;
          }

          if (result.status !== "rendered") {
            throw new Error(`Unexpected render status for ${target.key}: ${result.status}`);
          }

          const objectPath = mp4ObjectPath({
            kind: target.kind,
            slug: target.slug,
            digest: result.digest ?? target.digest
          });
          const url = await gcs.uploadFile({
            bucketName,
            localPath: tmpMp4,
            objectPath,
            contentType: "video/mp4",
            cacheControl: "public, max-age=31536000, immutable",
            contentDisposition: `attachment; filename="${target.slug}.mp4"`,
            storage
          });

          const prevObjectPath = manifest.items[target.key]?.object_path;
          await enqueueManifestUpdate(() => {
            manifest.items[target.key] = {
              status: "ready",
              kind: target.kind,
              slug: target.slug,
              digest: result.digest ?? target.digest,
              url: url || publicGcsUrl(bucketName, objectPath),
              object_path: objectPath,
              width: result.width,
              height: result.height,
              fps: result.fps,
              duration: result.duration,
              loops: result.loops,
              size_bytes: result.size_bytes,
              rendered_at: new Date().toISOString()
            };
          });

          if (prevObjectPath && prevObjectPath !== objectPath) {
            await gcs.deleteObjectIfExists({ bucketName, objectPath: prevObjectPath, storage });
          }

          rendered.push({ key: target.key, objectPath, size_bytes: result.size_bytes });
        } catch (err) {
          errors.push({ key: target.key, error: err.message });
        } finally {
          fs.rmSync(tmpMp4, { force: true });
        }
      }
    }

    const workerCount = Math.min(concurrency, Math.max(1, toRender.length));
    if (toRender.length > 0) {
      await Promise.all(Array.from({ length: workerCount }, () => workerLoop()));
    }

    const pruned = [];
    if (!filterSet) {
      const validKeys = new Set(allTargets.map((t) => t.key));
      const staleKeys = Object.keys(manifest.items).filter((k) => !validKeys.has(k));
      for (const staleKey of staleKeys) {
        const oldObj = manifest.items[staleKey]?.object_path;
        if (oldObj) {
          await gcs.deleteObjectIfExists({ bucketName, objectPath: oldObj, storage });
        }
        delete manifest.items[staleKey];
        pruned.push(staleKey);
        manifestDirty = true;
      }
    }

    if (manifestDirty) {
      manifest.updated_at = new Date().toISOString();
      await gcs.uploadJson({
        bucketName,
        objectPath: MANIFEST_OBJECT_PATH,
        data: manifest,
        cacheControl: "public, max-age=60",
        storage
      });
    }

    const summary = {
      bucket: bucketName,
      totalTargets: allTargets.length,
      selectedTargets: selectedTargets.length,
      cachedCount: cached.length,
      renderedCount: rendered.length,
      skippedCount: skipped.length,
      prunedCount: pruned.length,
      errorCount: errors.length,
      rendered,
      skipped,
      pruned,
      errors
    };
    log(JSON.stringify(summary, null, 2));

    if (errors.length > 0) {
      /** @type {Error & { summary?: typeof summary }} */
      const err = new Error(`Render loops finished with ${errors.length} error(s)`);
      err.summary = summary;
      throw err;
    }

    return summary;
  } finally {
    fs.rmSync(workRoot, { recursive: true, force: true });
  }
}

/**
 * Parses CLI arguments for the `render-loops` executable.
 *
 * @param {string[]} argv
 */
export function parseRenderLoopsArgs(argv) {
  const opts = {
    localRepoDir: "",
    dryRun: false,
    forceOverride: false,
    targetFilterOverride: "",
    help: false
  };

  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    if (arg === "--local-repo" && argv[i + 1]) {
      opts.localRepoDir = argv[i + 1];
      i += 1;
    } else if (arg === "--dry-run") {
      opts.dryRun = true;
    } else if (arg === "--force") {
      opts.forceOverride = true;
    } else if (arg === "--targets" && argv[i + 1]) {
      opts.targetFilterOverride = argv[i + 1];
      i += 1;
    } else if (arg === "--help" || arg === "-h") {
      opts.help = true;
    }
  }
  return opts;
}

/**
 * @param {string[]} [argv]
 */
export async function main(argv = process.argv.slice(2)) {
  const opts = parseRenderLoopsArgs(argv);
  if (opts.help) {
    console.log("Usage: render-loops [--local-repo <dir>] [--dry-run] [--force] [--targets <slug1,slug2>]");
    return;
  }
  await runRenderLoops(opts);
}
