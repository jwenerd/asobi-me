import functions from "@google-cloud/functions-framework";
import { JobsClient } from "@google-cloud/run";
import { Storage } from "@google-cloud/storage";

import { createLogger, serializeError } from "../shared/logger.mjs";
import { formatInitialStatusComment } from "../shared/status.mjs";
import {
  addLabel,
  addReaction,
  createComment,
  getInstallationToken,
  getPullRequest,
  removeLabel,
  updateComment
} from "./src/github.mjs";
import { routeGitHubEvent } from "./src/router.mjs";
import { DeliveryDeduper, isAllowedActor, verifySignature } from "./src/verify.mjs";

const jobsClient = new JobsClient();
const storage = new Storage();
const deduper = new DeliveryDeduper();
const baseLogger = createLogger({ component: "asobi-webhook" });

/**
 * @param {string} name
 * @returns {string}
 */
function envRequired(name) {
  const value = process.env[name];
  if (!value) throw new Error(`Missing required environment variable: ${name}`);
  return value;
}

/**
 * @param {import("@google-cloud/functions-framework").Request} req
 * @returns {Buffer}
 */
function getRawBody(req) {
  if (Buffer.isBuffer(req.rawBody)) return req.rawBody;
  if (typeof req.rawBody === "string") return Buffer.from(req.rawBody, "utf8");
  if (typeof req.body === "string") return Buffer.from(req.body, "utf8");
  return Buffer.from(JSON.stringify(req.body ?? {}), "utf8");
}

functions.http("githubWebhook", async (req, res) => {
  if (req.method !== "POST") {
    res.status(405).json({ error: "Method Not Allowed" });
    return;
  }

  let log = baseLogger;
  /** @type {number | null} */
  let lockIssueNumber = null;
  /** @type {string | null} */
  let lockRepoSlug = null;
  /** @type {number | null} */
  let statusCommentId = null;
  /** @type {string | null} */
  let cachedToken = null;

  try {
    const webhookSecret = envRequired("GITHUB_WEBHOOK_SECRET");
    const signatureHeader = req.get("x-hub-signature-256");
    const rawBody = getRawBody(req);

    if (!verifySignature({ rawBody, signatureHeader, secret: webhookSecret })) {
      res.status(401).json({ error: "Invalid webhook signature" });
      return;
    }

    const deliveryId = req.get("x-github-delivery");
    const eventName = req.get("x-github-event");
    log = baseLogger.child({ deliveryId, eventName });

    if (deduper.seenBefore(deliveryId)) {
      res.status(200).json({ status: "ignored", reason: "duplicate delivery" });
      return;
    }

    const payload = typeof req.body === "object" && req.body !== null ? req.body : JSON.parse(rawBody.toString("utf8"));

    const allowedLogin = process.env.ALLOWED_GITHUB_LOGIN || "jwenerd";
    if (!isAllowedActor(payload, allowedLogin)) {
      res.status(200).json({ status: "ignored", reason: "actor not allowlisted or bot" });
      return;
    }

    const repoSlug = process.env.REPO_SLUG || payload?.repository?.full_name || "jwenerd/asobi-me";
    lockRepoSlug = repoSlug;
    const appId = envRequired("GITHUB_APP_ID");
    const privateKeyPem = envRequired("GITHUB_APP_PRIVATE_KEY").replace(/\\n/g, "\n");
    const installationId = payload?.installation?.id;

    let prHeadRef = null;
    const ensureToken = async () => {
      if (!cachedToken) {
        cachedToken = await getInstallationToken({ appId, privateKeyPem, repoSlug, installationId });
      }
      return cachedToken;
    };

    if (eventName === "issue_comment" && payload?.issue?.pull_request && payload?.action === "created") {
      const token = await ensureToken();
      const pr = await getPullRequest({ repoSlug, prNumber: payload.issue.number, token });
      prHeadRef = pr?.head?.ref ?? null;
    }

    const decision = routeGitHubEvent({ eventName, payload, prHeadRef });
    if (decision.action === "ignore") {
      res.status(200).json({ status: "ignored", reason: decision.reason });
      return;
    }

    if (decision.action === "cleanup_gcs") {
      const bucketName = envRequired("PREVIEW_BUCKET");
      await storage.bucket(bucketName).deleteFiles({ prefix: decision.prefix, force: true });
      log.info("Cleaned PR preview bucket prefix", { prNumber: decision.prNumber, prefix: decision.prefix });
      res.status(200).json({ status: "cleaned", prefix: decision.prefix });
      return;
    }

    if (decision.action === "dispatch_render") {
      const projectId = envRequired("GCP_PROJECT_ID");
      const region = process.env.GCP_REGION || "us-central1";
      const renderJobName = envRequired("RENDER_JOB_NAME");
      const fullJobName = `projects/${projectId}/locations/${region}/jobs/${renderJobName}`;

      const [operation] = await jobsClient.runJob({
        name: fullJobName,
        overrides: {
          containerOverrides: [
            {
              env: [
                { name: "GITHUB_DELIVERY_ID", value: String(deliveryId || "") },
                { name: "PUSH_SHA", value: String(decision.sha || "") }
              ]
            }
          ]
        }
      });

      const execution = operation?.metadata?.name || operation?.name || fullJobName;
      log.info("Dispatched render job", { jobType: "render", sha: decision.sha, execution });
      res.status(200).json({
        status: "dispatched",
        jobType: "render",
        sha: decision.sha,
        execution
      });
      return;
    }

    // Validate Cloud Run dispatch configuration before executing GitHub side effects.
    const projectId = envRequired("GCP_PROJECT_ID");
    const region = process.env.GCP_REGION || "us-central1";
    const jobName = decision.jobType === "build" ? envRequired("BUILD_JOB_NAME") : envRequired("CONCEPT_JOB_NAME");
    const fullJobName = `projects/${projectId}/locations/${region}/jobs/${jobName}`;

    log = log.child({
      issueNumber: decision.issueNumber,
      prNumber: decision.prNumber ?? undefined,
      jobType: decision.jobType,
      command: decision.command
    });

    const token = await ensureToken();
    const dispatchedAtMs = Date.now();
    const statusLabel = decision.command || decision.jobType;
    const initialStatusBody = formatInitialStatusComment({
      label: statusLabel,
      jobType: decision.jobType
    });

    const [, , statusComment] = await Promise.all([
      addReaction({
        repoSlug,
        issueNumber: decision.issueNumber,
        commentId: decision.commentId,
        content: "eyes",
        token
      }),
      addLabel({
        repoSlug,
        issueNumber: decision.issueNumber,
        label: "agent:running",
        token
      }),
      createComment({
        repoSlug,
        issueNumber: decision.issueNumber,
        body: initialStatusBody,
        token
      }).catch((err) => {
        log.warn("Non-fatal error creating initial status comment", serializeError(err));
        return null;
      })
    ]);
    lockIssueNumber = decision.issueNumber;
    statusCommentId = statusComment?.id ?? null;

    const envOverrides = [
      { name: "EVENT_NAME", value: String(eventName) },
      { name: "JOB_TYPE", value: String(decision.jobType) },
      { name: "COMMAND", value: String(decision.command || "") },
      { name: "BUILD_TARGET", value: String(decision.buildTarget || "") },
      { name: "BANK_KIND", value: String(decision.bankKind || "") },
      { name: "SKILL_NAME", value: String(decision.skillName || "") },
      { name: "MODEL_OVERRIDE", value: String(decision.modelOverride || "") },
      { name: "RESET_SESSION", value: decision.resetSession ? "1" : "" },
      { name: "ISSUE_NUMBER", value: String(decision.issueNumber || "") },
      { name: "PR_NUMBER", value: String(decision.prNumber || "") },
      { name: "COMMENT_ID", value: String(decision.commentId || "") },
      { name: "AGENT_BRANCH", value: String(decision.branch || "") },
      { name: "INSTALLATION_ID", value: String(installationId || "") },
      { name: "GITHUB_DELIVERY_ID", value: String(deliveryId || "") },
      { name: "STATUS_COMMENT_ID", value: String(statusCommentId || "") },
      { name: "DISPATCHED_AT_MS", value: String(dispatchedAtMs) }
    ];

    // Initiates the Cloud Run Job execution without waiting for job completion.
    const [operation] = await jobsClient.runJob({
      name: fullJobName,
      overrides: {
        containerOverrides: [{ env: envOverrides }]
      }
    });

    const execution = operation?.metadata?.name || operation?.name || fullJobName;
    log.info("Dispatched Cloud Run job", { execution });
    res.status(200).json({
      status: "dispatched",
      jobType: decision.jobType,
      command: decision.command,
      execution
    });
  } catch (err) {
    const errMsg = err instanceof Error ? err.message : String(err);
    if (statusCommentId && lockRepoSlug && cachedToken) {
      await updateComment({
        repoSlug: lockRepoSlug,
        commentId: statusCommentId,
        body: `😕 Failed to dispatch Cloud Run job: \`${errMsg}\``,
        token: cachedToken
      }).catch(() => {});
    }
    if (lockIssueNumber && lockRepoSlug && cachedToken) {
      await removeLabel({
        repoSlug: lockRepoSlug,
        issueNumber: lockIssueNumber,
        label: "agent:running",
        token: cachedToken
      }).catch(() => {});
    }
    log.error("Webhook handler error", serializeError(err));
    res.status(500).json({ error: "Internal Server Error" });
  }
});
