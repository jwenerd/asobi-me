import { parseSlashCommands } from "../../shared/commands.mjs";

export { parseSlashCommands };

export function isRenderAffectingPath(filePath) {
  const clean = String(filePath ?? "").replace(/^\/+/, "");
  if (!clean) return false;

  if (clean.startsWith("sketches/") || clean.startsWith("sequences/")) {
    const base = clean.split("/").pop();
    return base !== "SPEC.md" && base !== ".DS_Store";
  }
  return false;
}

export function extractRenderTargetKey(filePath) {
  if (!isRenderAffectingPath(filePath)) return null;
  const clean = String(filePath ?? "").replace(/^\/+/, "");
  const match = clean.match(/^(sketches|sequences)\/([^/]+)\//);
  if (!match) return null;
  return match[1] === "sketches" ? `sketch/${match[2]}` : `sequence/${match[2]}`;
}

function labelNames(issueOrPr) {
  return new Set((issueOrPr?.labels ?? []).map((l) => (typeof l === "string" ? l : l.name)).filter(Boolean));
}

function buildIssueDispatch({ parsed, issueNumber, commentId = null }) {
  if (parsed.command === "build") {
    return {
      action: "dispatch",
      jobType: "build",
      command: parsed.buildTarget ? `build_${parsed.buildTarget}` : "build",
      buildTarget: parsed.buildTarget ?? "",
      skillName: parsed.skillName ?? "",
      modelOverride: parsed.modelOverride ?? "",
      resetSession: parsed.resetSession,
      issueNumber,
      prNumber: null,
      commentId,
      branch: `agent/issue-${issueNumber}`
    };
  }

  return {
    action: "dispatch",
    jobType: "concept",
    command: parsed.command ?? "concept",
    bankKind: parsed.bankKind ?? "",
    skillName: parsed.skillName ?? "",
    modelOverride: parsed.modelOverride ?? "",
    resetSession: parsed.resetSession,
    issueNumber,
    prNumber: null,
    commentId
  };
}

/**
 * Pure event router mapping `(eventName, payload)` to an execution decision.
 * For `issue_comment` on a PR, callers may provide `prHeadRef` resolved via the GitHub API.
 */
export function routeGitHubEvent({ eventName, payload, prHeadRef = null }) {
  if (eventName === "issues") {
    if (payload?.action !== "opened") {
      return { action: "ignore", reason: `unsupported issues action: ${payload?.action}` };
    }

    const issue = payload.issue;
    const labels = labelNames(issue);
    if (!labels.has("agent:concept")) {
      return { action: "ignore", reason: "issue missing agent:concept label" };
    }
    if (labels.has("agent:running")) {
      return { action: "ignore", reason: "agent:running lock already present" };
    }

    const parsed = parseSlashCommands(issue.body);
    return buildIssueDispatch({ parsed, issueNumber: issue.number, commentId: null });
  }

  if (eventName === "issue_comment") {
    if (payload?.action !== "created") {
      return { action: "ignore", reason: `unsupported issue_comment action: ${payload?.action}` };
    }

    const issue = payload.issue;
    const comment = payload.comment;
    const labels = labelNames(issue);

    if (labels.has("agent:running")) {
      return { action: "ignore", reason: "agent:running lock already present" };
    }

    const parsed = parseSlashCommands(comment?.body);
    const isPr = Boolean(issue?.pull_request);

    if (isPr) {
      const isAgentBranch = typeof prHeadRef === "string" && prHeadRef.startsWith("agent/issue-");
      const hasAgentLabel = labels.has("agent:built") || labels.has("agent:concept");
      if (!isAgentBranch && !hasAgentLabel) {
        return { action: "ignore", reason: "comment is not on an agent PR" };
      }

      return {
        action: "dispatch",
        jobType: "build",
        command: parsed.command === "preview" || parsed.command === "skill" ? parsed.command : "pr_iterate",
        buildTarget: parsed.buildTarget ?? "",
        skillName: parsed.skillName ?? "",
        modelOverride: parsed.modelOverride ?? "",
        resetSession: parsed.resetSession,
        issueNumber: issue.number,
        prNumber: issue.number,
        commentId: comment.id,
        branch: prHeadRef ?? ""
      };
    }

    if (!labels.has("agent:concept") && !labels.has("agent:built")) {
      return { action: "ignore", reason: "issue missing agent:concept or agent:built label" };
    }

    return buildIssueDispatch({ parsed, issueNumber: issue.number, commentId: comment.id });
  }

  if (eventName === "pull_request") {
    if (payload?.action !== "closed") {
      return { action: "ignore", reason: `unsupported pull_request action: ${payload?.action}` };
    }

    const pr = payload.pull_request;
    const headRef = pr?.head?.ref ?? "";
    if (!headRef.startsWith("agent/issue-") && !headRef.startsWith("agent/bank-issue-")) {
      return { action: "ignore", reason: "closed PR is not an agent branch" };
    }

    return {
      action: "cleanup_gcs",
      prNumber: pr.number,
      prefix: `pr-previews/pr-${pr.number}/`
    };
  }

  if (eventName === "push") {
    if (payload?.ref !== "refs/heads/main") {
      return { action: "ignore", reason: `push is not to main: ${payload?.ref}` };
    }
    if (payload?.deleted === true) {
      return { action: "ignore", reason: "main branch deletion ignored" };
    }

    const commits = Array.isArray(payload?.commits) ? payload.commits : [];
    let targetKeys = [];
    if (commits.length > 0) {
      const changedFiles = commits.flatMap((c) => [
        ...(Array.isArray(c?.added) ? c.added : []),
        ...(Array.isArray(c?.modified) ? c.modified : []),
        ...(Array.isArray(c?.removed) ? c.removed : [])
      ]);
      if (!changedFiles.some((f) => isRenderAffectingPath(f))) {
        return { action: "ignore", reason: "push has no render-affecting changes" };
      }
      targetKeys = [...new Set(changedFiles.map(extractRenderTargetKey).filter(Boolean))].sort();
    }

    return {
      action: "dispatch_render",
      ref: payload.ref,
      sha: payload?.after || "",
      targetKeys
    };
  }

  return { action: "ignore", reason: `unsupported event: ${eventName}` };
}
