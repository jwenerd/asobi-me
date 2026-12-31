import fs from "node:fs";
import path from "node:path";

import { createLogger, serializeError } from "../../shared/logger.mjs";
import { parseSlashCommands, resolveModel } from "./commands.mjs";
import { invokeGemini } from "./gemini.mjs";
import { cloneRepo } from "./git.mjs";
import {
  createComment,
  deleteComment,
  getComment,
  getInstallationToken,
  getIssue,
  listIssueComments,
  removeLabel,
  swapReaction,
  updateComment
} from "./github.mjs";
import { downloadAttachments, extractAttachmentUrls } from "./images.mjs";
import { runBankLane } from "./lanes/bank.mjs";
import { runBuildLane } from "./lanes/build.mjs";
import { runConceptLane } from "./lanes/concept.mjs";
import { buildAgentPrompt, formatTurnFooter } from "./prompts.mjs";
import { clearLocalGeminiSessions } from "./sessions.mjs";
import { buildCloudRunLogUrl, StatusTracker } from "./status.mjs";

const baseLogger = createLogger({ component: "asobi-worker" });

/**
 * @param {string[]} argv
 */
export function parseCliArgs(argv) {
  const args = { localFixture: /** @type {string | null} */ (null), dryRun: false, invokeGemini: false };
  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (a === "--local-fixture" && argv[i + 1]) {
      args.localFixture = argv[++i];
    } else if (a === "--dry-run") {
      args.dryRun = true;
    } else if (a === "--invoke-gemini") {
      args.invokeGemini = true;
    }
  }
  return args;
}

/**
 * @param {{ localFixture: string | null, dryRun: boolean, invokeGemini: boolean }} cli
 */
export async function runLocalFixture(cli) {
  if (!cli.localFixture) {
    throw new Error("Missing --local-fixture path");
  }
  const fixturePath = path.resolve(cli.localFixture);
  const fixture = JSON.parse(fs.readFileSync(fixturePath, "utf8"));
  const jobType = fixture.jobType || "concept";
  const parsed = parseSlashCommands(fixture.triggerBody || fixture.issue?.body || "");
  const model = resolveModel({ jobType, modelOverride: parsed.modelOverride });
  const mode = fixture.mode || (parsed.command === "bank" || parsed.command === "build" ? parsed.command : jobType);

  const prompt = buildAgentPrompt({
    mode,
    skillName: parsed.skillName || "",
    buildTarget: parsed.buildTarget || "",
    bankKind: parsed.bankKind || "",
    issue: fixture.issue,
    comments: fixture.comments || [],
    attachmentPaths: fixture.attachmentPaths || [],
    triggerBody: parsed.promptText || fixture.triggerBody || "",
    repoDir: process.cwd()
  });

  console.log("=== LOCAL DRY-RUN SUMMARY ===");
  console.log(`Mode: ${mode} | JobType: ${jobType} | Model: ${model}`);
  console.log(`Prompt length: ${prompt.length} chars`);
  console.log("--- Prompt Preview (first 800 chars) ---");
  console.log(prompt.slice(0, 800));

  if (cli.invokeGemini && !cli.dryRun) {
    const out = await invokeGemini({ prompt, model, cwd: process.cwd() });
    console.log("--- Gemini Response ---");
    console.log(out);
  }
}

/**
 * Extracts per-turn worker parameters from environment variables (CLI / Job mode).
 *
 * @param {NodeJS.ProcessEnv} [env]
 */
export function paramsFromEnv(env = process.env) {
  return {
    issueNumber: Number(env.ISSUE_NUMBER || env.PR_NUMBER) || 0,
    prNumber: env.PR_NUMBER ? Number(env.PR_NUMBER) : null,
    commentId: env.COMMENT_ID ? Number(env.COMMENT_ID) : null,
    jobType: env.JOB_TYPE || "concept",
    command: env.COMMAND || env.JOB_TYPE || "concept",
    buildTarget: env.BUILD_TARGET || "",
    bankKind: env.BANK_KIND || "",
    skillName: env.SKILL_NAME || "",
    modelOverride: env.MODEL_OVERRIDE || "",
    resetSession: env.RESET_SESSION === "1",
    statusCommentId: env.STATUS_COMMENT_ID ? Number(env.STATUS_COMMENT_ID) : null,
    dispatchedAtMs: Number(env.DISPATCHED_AT_MS) || 0,
    branch: env.AGENT_BRANCH || "",
    installationId: env.INSTALLATION_ID || undefined,
    deliveryId: env.GITHUB_DELIVERY_ID || undefined
  };
}

/**
 * Executes a single creative agent turn (invoked either from CLI or the Cloud Run Service HTTP handler).
 *
 * @param {Record<string, any> | null} [params]
 * @param {{ exitOnFailure?: boolean }} [options]
 * @returns {Promise<{ succeeded: boolean, error?: string }>}
 */
export async function runCloudWorker(params = null, { exitOnFailure = true } = {}) {
  const input = params ? { ...paramsFromEnv(process.env), ...params } : paramsFromEnv(process.env);
  const repoSlug = process.env.REPO_SLUG || "jwenerd/asobi-me";
  const appId = process.env.GITHUB_APP_ID;
  const privateKeyPem = (process.env.GITHUB_APP_PRIVATE_KEY || "").replace(/\\n/g, "\n");
  const installationId = input.installationId ? String(input.installationId) : undefined;
  const issueNumber = Number(input.issueNumber || input.prNumber);
  const prNumberEnv = input.prNumber ? Number(input.prNumber) : null;
  const commentId = input.commentId ? Number(input.commentId) : null;
  const jobType = String(input.jobType || "concept");
  const command = String(input.command || jobType);
  const buildTarget = String(input.buildTarget || "");
  const bankKind = String(input.bankKind || "");
  const skillName = String(input.skillName || "");
  const modelOverride = String(input.modelOverride || "");
  const resetSession = input.resetSession === true || String(input.resetSession) === "1";
  const previewBucket = process.env.PREVIEW_BUCKET;
  const sessionsBucket = process.env.SESSIONS_BUCKET || "";
  const statusCommentId = input.statusCommentId ? Number(input.statusCommentId) : null;
  const startedAtMs = Number(input.dispatchedAtMs) || Date.now();
  const agentBranch = String(input.branch || "");
  const deliveryId = input.deliveryId ? String(input.deliveryId) : undefined;

  if (!appId || !privateKeyPem || !issueNumber) {
    throw new Error("Missing required GITHUB_APP_ID, GITHUB_APP_PRIVATE_KEY, or ISSUE_NUMBER.");
  }

  const log = baseLogger.child({
    issueNumber,
    prNumber: prNumberEnv ?? undefined,
    jobType,
    command,
    deliveryId
  });

  const token = await getInstallationToken({ appId, privateKeyPem, repoSlug, installationId });
  const workspaceRoot = process.env.WORKSPACE_ROOT || "/workspace";
  const repoDir = path.join(workspaceRoot, "repo");
  const attachDir = path.join(workspaceRoot, "attachments");
  const siteOutDir = path.join(workspaceRoot, "pr-site");
  fs.mkdirSync(workspaceRoot, { recursive: true });
  fs.rmSync(repoDir, { recursive: true, force: true });
  fs.rmSync(attachDir, { recursive: true, force: true });
  fs.rmSync(siteOutDir, { recursive: true, force: true });
  let succeeded = false;
  /** @type {string | undefined} */
  let errorSummary;

  const model = resolveModel({ jobType, modelOverride, env: process.env });
  const usesGemini = command !== "preview";
  const logUrl = buildCloudRunLogUrl({
    projectId: process.env.GCP_PROJECT_ID,
    region: process.env.GCP_REGION || "us-central1",
    serviceName: process.env.K_SERVICE || undefined,
    deliveryId,
    jobName: process.env.CLOUD_RUN_JOB,
    executionName: process.env.CLOUD_RUN_EXECUTION
  });
  const tracker = new StatusTracker({
    command,
    model: usesGemini ? model : null,
    startedAtMs,
    logUrl,
    onUpdate: statusCommentId ? (body) => updateComment({ repoSlug, commentId: statusCommentId, body, token }) : null
  });

  /**
   * @param {{ body: string, includeModel?: boolean }} params
   */
  function formatFinalReply({ body, includeModel = usesGemini }) {
    tracker.stopHeartbeat();
    const now = Date.now();
    const statusTrace = tracker.formatStatusTrace(now);
    return [String(body).trim(), statusTrace, tracker.formatFinalTiming(now, { includeModel })]
      .filter(Boolean)
      .join("\n\n");
  }

  /**
   * @param {{ targetIssueNumber: number, body: string, replaceStatus?: boolean, includeModel?: boolean }} params
   */
  async function publishFinalReply({ targetIssueNumber, body, replaceStatus = true, includeModel = usesGemini }) {
    const finalBody = formatFinalReply({ body, includeModel });
    await createComment({ repoSlug, issueNumber: targetIssueNumber, body: finalBody, token });
    if (replaceStatus && statusCommentId) {
      await deleteComment({ repoSlug, commentId: statusCommentId, token }).catch(() => {});
    }
  }

  try {
    tracker.startHeartbeat(25000);
    await tracker.startStep("Cloning repository & reading thread");

    const issue = await getIssue({ repoSlug, issueNumber, token });
    let triggerSource = issue.body ?? "";
    if (commentId) {
      const triggerComment = await getComment({ repoSlug, commentId, token });
      triggerSource = triggerComment?.body ?? "";
    }

    /** @type {any[] | null} */
    let cachedComments = null;
    const loadComments = async () => {
      if (!cachedComments) {
        cachedComments = await listIssueComments({ repoSlug, issueNumber, token });
      }
      return cachedComments;
    };

    const urls = extractAttachmentUrls(triggerSource);
    const attachmentPaths = await downloadAttachments({ urls, destDir: attachDir, token, log });
    const attachmentDirs = attachmentPaths.length > 0 ? [attachDir] : [];
    const parsedTrigger = parseSlashCommands(triggerSource);
    const triggerBody = parsedTrigger.promptText;

    await cloneRepo({ token, repoSlug, repoDir });

    const ctx = {
      repoSlug,
      token,
      issueNumber,
      prNumberEnv,
      commentId,
      statusCommentId,
      command,
      buildTarget,
      bankKind,
      skillName,
      previewBucket,
      sessionsBucket,
      resetSession,
      agentBranch,
      issue,
      loadComments,
      triggerSource,
      triggerBody,
      attachmentPaths,
      attachmentDirs,
      repoDir,
      siteOutDir,
      model,
      tracker,
      formatFinalReply,
      publishFinalReply
    };

    if (command === "concept" || (command === "skill" && jobType === "concept")) {
      await runConceptLane(ctx);
    } else if (command === "bank") {
      await runBankLane(ctx);
    } else {
      await runBuildLane(ctx);
    }

    succeeded = true;
    log.info("Worker execution completed", { model });
  } catch (err) {
    log.error("Worker execution failed", serializeError(err));
    const firstLine = (err instanceof Error ? err.message : String(err)).split("\n")[0];
    errorSummary = firstLine;
    const errorMsg = [
      `Agent run failed: \`${firstLine}\``,
      logUrl ? `\n[View Cloud Run execution logs](${logUrl})` : "",
      "",
      formatTurnFooter({
        summaryBullets: ["Encountered an error before completing the turn; `agent:running` lock has been cleared."],
        options: [
          "Reply again to retry this step.",
          "Comment `/fresh` with your message to start a clean Gemini session.",
          "Comment `/neon` with your message to retry with the higher-tier model, or `/fast` to use the faster model."
        ]
      })
    ]
      .filter(Boolean)
      .join("\n");

    await publishFinalReply({
      targetIssueNumber: issueNumber,
      body: errorMsg,
      replaceStatus: true,
      includeModel: false
    }).catch(() => {});
    if (exitOnFailure) {
      process.exitCode = 1;
    }
  } finally {
    tracker.stopHeartbeat();
    await swapReaction({
      repoSlug,
      issueNumber,
      commentId,
      nextReaction: succeeded ? "rocket" : "confused",
      token
    }).catch(() => {});
    await removeLabel({ repoSlug, issueNumber, label: "agent:running", token }).catch(() => {});
    clearLocalGeminiSessions();
    fs.rmSync(repoDir, { recursive: true, force: true });
    fs.rmSync(attachDir, { recursive: true, force: true });
    fs.rmSync(siteOutDir, { recursive: true, force: true });
  }

  return errorSummary ? { succeeded, error: errorSummary } : { succeeded };
}

/**
 * @param {string[]} [argv]
 */
export async function main(argv = process.argv.slice(2)) {
  const cli = parseCliArgs(argv);
  if (cli.localFixture) {
    await runLocalFixture(cli);
  } else {
    await runCloudWorker();
  }
}
