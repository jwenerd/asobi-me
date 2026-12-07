const VALID_SKILLS = /^[a-z0-9][a-z0-9-]*$/;

export function isRenderAffectingPath(filePath) {
  const clean = String(filePath ?? "").replace(/^\/+/, "");
  if (!clean) return false;

  if (clean.startsWith("sketches/") || clean.startsWith("sequences/")) {
    const base = clean.split("/").pop();
    return base !== "SPEC.md" && base !== ".DS_Store";
  }
  return false;
}

/**
 * Parses leading slash commands from an Issue/PR comment body.
 * Supports combining `/fast` or `/model <name>` with another command or normal prose.
 */
export function parseSlashCommands(body) {
  const lines = String(body ?? "").split(/\r?\n/);
  let command = null;
  let buildTarget = null;
  let bankKind = null;
  let skillName = null;
  let modelOverride = null;
  let resetSession = false;
  const remainingLines = [];

  let inLeadingCommands = true;
  for (const line of lines) {
    const trimmed = line.trim();
    if (inLeadingCommands && trimmed === "") {
      continue;
    }

    if (inLeadingCommands && trimmed.startsWith("/")) {
      const tokens = trimmed.split(/\s+/);
      const head = tokens[0].toLowerCase();

      if (head === "/fast") {
        modelOverride = "fast";
        continue;
      }
      if (head === "/fresh") {
        resetSession = true;
        continue;
      }
      if (head === "/model" && tokens[1]) {
        modelOverride = tokens[1];
        continue;
      }
      if (head === "/bank" && !command) {
        command = "bank";
        const arg = tokens[1]?.toLowerCase();
        if (arg === "concept" || arg === "sketch" || arg === "sequence") {
          bankKind = arg;
        }
        continue;
      }
      if (head === "/build" && !command) {
        const arg = tokens[1]?.toLowerCase();
        if (arg === "sketch" || arg === "sequence") {
          command = "build";
          buildTarget = arg;
          continue;
        }
      }
      if (head === "/skill" && tokens[1] && !command) {
        const candidate = tokens[1].toLowerCase();
        if (VALID_SKILLS.test(candidate)) {
          command = "skill";
          skillName = candidate;
          continue;
        }
      }
      if (head === "/preview" && !command) {
        command = "preview";
        continue;
      }
    }

    inLeadingCommands = false;
    remainingLines.push(line);
  }

  return {
    command,
    buildTarget,
    bankKind,
    skillName,
    modelOverride,
    resetSession,
    promptText: remainingLines.join("\n").trim()
  };
}

function labelNames(issueOrPr) {
  return new Set((issueOrPr?.labels ?? []).map((l) => (typeof l === "string" ? l : l.name)).filter(Boolean));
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
    return {
      action: "dispatch",
      jobType: "concept",
      command: parsed.command ?? "concept",
      skillName: parsed.skillName ?? "",
      modelOverride: parsed.modelOverride ?? "",
      resetSession: parsed.resetSession,
      issueNumber: issue.number,
      prNumber: null,
      commentId: null,
      triggerBody: issue.body ?? ""
    };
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
        command: parsed.command ?? "pr_iterate",
        buildTarget: parsed.buildTarget ?? "",
        skillName: parsed.skillName ?? "",
        modelOverride: parsed.modelOverride ?? "",
        resetSession: parsed.resetSession,
        issueNumber: issue.number,
        prNumber: issue.number,
        commentId: comment.id,
        branch: prHeadRef ?? "",
        triggerBody: comment?.body ?? ""
      };
    }

    if (!labels.has("agent:concept") && !labels.has("agent:built")) {
      return { action: "ignore", reason: "issue missing agent:concept or agent:built label" };
    }

    if (parsed.command === "build") {
      return {
        action: "dispatch",
        jobType: "build",
        command: `build_${parsed.buildTarget}`,
        buildTarget: parsed.buildTarget,
        skillName: parsed.skillName ?? "",
        modelOverride: parsed.modelOverride ?? "",
        resetSession: parsed.resetSession,
        issueNumber: issue.number,
        prNumber: null,
        commentId: comment.id,
        branch: `agent/issue-${issue.number}`,
        triggerBody: comment?.body ?? ""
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
      issueNumber: issue.number,
      prNumber: null,
      commentId: comment.id,
      triggerBody: comment?.body ?? ""
    };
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
    if (commits.length > 0) {
      const changedFiles = commits.flatMap((c) => [
        ...(Array.isArray(c?.added) ? c.added : []),
        ...(Array.isArray(c?.modified) ? c.modified : []),
        ...(Array.isArray(c?.removed) ? c.removed : [])
      ]);
      if (!changedFiles.some((f) => isRenderAffectingPath(f))) {
        return { action: "ignore", reason: "push has no render-affecting changes" };
      }
    }

    return {
      action: "dispatch_render",
      ref: payload.ref,
      sha: payload?.after || ""
    };
  }

  return { action: "ignore", reason: `unsupported event: ${eventName}` };
}
