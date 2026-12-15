import { execFileSync, spawn, spawnSync } from "node:child_process";

export function runCmdResult(cmd, args, { cwd = undefined, env = process.env, timeoutMs = 0, spawnImpl = spawn } = {}) {
  return new Promise((resolve, reject) => {
    const child = spawnImpl(cmd, args, {
      cwd,
      env,
      stdio: ["ignore", "pipe", "pipe"]
    });
    const stdoutChunks = [];
    const stderrChunks = [];
    let timedOut = false;
    /** @type {ReturnType<typeof setTimeout> | null} */
    let timeoutTimer = null;
    /** @type {ReturnType<typeof setTimeout> | null} */
    let killTimer = null;

    const clearTimers = () => {
      if (timeoutTimer) {
        clearTimeout(timeoutTimer);
        timeoutTimer = null;
      }
      if (killTimer) {
        clearTimeout(killTimer);
        killTimer = null;
      }
    };

    if (timeoutMs > 0) {
      timeoutTimer = setTimeout(() => {
        timedOut = true;
        try {
          child.kill("SIGTERM");
        } catch {
          // ignore
        }
        killTimer = setTimeout(() => {
          try {
            child.kill("SIGKILL");
          } catch {
            // ignore
          }
        }, 5000);
        killTimer.unref?.();
      }, timeoutMs);
      timeoutTimer.unref?.();
    }

    child.stdout.on("data", (chunk) => stdoutChunks.push(chunk));
    child.stderr.on("data", (chunk) => stderrChunks.push(chunk));
    child.on("error", (err) => {
      clearTimers();
      reject(err);
    });
    child.on("close", (code) => {
      clearTimers();
      const stdout = Buffer.concat(stdoutChunks).toString("utf8");
      const stderr = Buffer.concat(stderrChunks).toString("utf8");
      if (timedOut) {
        const timeoutErr = `Command timed out after ${Math.round(timeoutMs / 1000)}s`;
        resolve({
          code: 124,
          stdout,
          stderr: stderr ? `${stderr}\n${timeoutErr}` : timeoutErr
        });
        return;
      }
      resolve({
        code: code ?? 1,
        stdout,
        stderr
      });
    });
  });
}

export async function runCmd(cmd, args, opts = {}) {
  const { code, stdout, stderr } = await runCmdResult(cmd, args, opts);
  if (code !== 0) {
    throw new Error(`${cmd} ${args.join(" ")} failed (${code}):\n${stderr || stdout}`);
  }
  return stdout;
}

export function parsePorcelainFiles(statusOut) {
  return String(statusOut ?? "")
    .split(/\r?\n/)
    .filter(Boolean)
    .map((line) => {
      const raw = line.slice(3).trim();
      const arrowIdx = raw.indexOf(" -> ");
      return arrowIdx === -1 ? raw : raw.slice(arrowIdx + 4).trim();
    })
    .filter(Boolean);
}

export function detectDirtyFiles(cwd) {
  const statusOut = execFileSync("git", ["status", "--porcelain"], { cwd, encoding: "utf8" });
  return parsePorcelainFiles(statusOut);
}

export function detectChangedFiles(cwd) {
  const diffOut = execFileSync("git", ["diff", "--name-only", "origin/main...HEAD"], { cwd, encoding: "utf8" });
  return [...new Set([...diffOut.split(/\r?\n/).filter(Boolean), ...detectDirtyFiles(cwd)])];
}

export function detectPieceFromPaths(paths) {
  for (const file of paths) {
    const seqMatch = file.match(/^sequences\/([^/]+)\//);
    if (seqMatch) return { kind: "sequence", slug: seqMatch[1] };
    const sketchMatch = file.match(/^sketches\/([^/]+)\//);
    if (sketchMatch) return { kind: "sketch", slug: sketchMatch[1] };
  }
  return null;
}

export async function cloneRepo({ token, repoSlug, repoDir }) {
  const cloneUrl = `https://x-access-token:${token}@github.com/${repoSlug}.git`;
  await runCmd("git", ["clone", "--depth", "50", "--no-single-branch", cloneUrl, repoDir]);
  await runCmd("git", ["config", "user.name", "asobi-agent[bot]"], { cwd: repoDir });
  await runCmd("git", ["config", "user.email", "asobi-agent[bot]@users.noreply.github.com"], { cwd: repoDir });
}

export async function checkoutOrCreateBranch({ repoDir, branch }) {
  const remoteBranchCheck = spawnSync("git", ["ls-remote", "--heads", "origin", branch], {
    cwd: repoDir,
    encoding: "utf8"
  });
  if (remoteBranchCheck.stdout.trim()) {
    await runCmd("git", ["fetch", "origin", `${branch}:refs/remotes/origin/${branch}`], { cwd: repoDir });
    await runCmd("git", ["checkout", "-B", branch, `origin/${branch}`], { cwd: repoDir });
  } else {
    await runCmd("git", ["checkout", "-B", branch], { cwd: repoDir });
  }
}

export async function commitAndPush({ repoDir, branch, message, forceWithLease = false }) {
  await runCmd("git", ["add", "-A"], { cwd: repoDir });
  const dirty = (await runCmd("git", ["status", "--porcelain"], { cwd: repoDir })).trim();
  if (!dirty) {
    return { committed: false };
  }
  await runCmd("git", ["commit", "-m", message], { cwd: repoDir });
  const pushArgs = ["push", "-u", "origin", branch, ...(forceWithLease ? ["--force-with-lease"] : [])];
  await runCmd("git", pushArgs, { cwd: repoDir });
  return { committed: true };
}
