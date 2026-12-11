import { STATUS_COMMENT_PREFIX } from "../../shared/status.mjs";

export function formatDuration(ms) {
  const totalSec = Math.max(0, Math.round(ms / 1000));
  if (totalSec < 60) {
    return `${totalSec}s`;
  }
  const hours = Math.floor(totalSec / 3600);
  const mins = Math.floor((totalSec % 3600) / 60);
  const secs = totalSec % 60;
  if (hours > 0) {
    return `${hours}h ${mins}m`;
  }
  return secs > 0 ? `${mins}m ${secs}s` : `${mins}m`;
}

function truncateText(value, maxLen) {
  const clean = String(value ?? "")
    .replace(/\s+/g, " ")
    .trim();
  if (clean.length <= maxLen) return clean;
  return `${clean.slice(0, Math.max(0, maxLen - 1))}…`;
}

function cleanRepoPath(filePath) {
  return String(filePath ?? "")
    .replace(/^\/workspace\/repo\//, "")
    .replace(/^\.\//, "");
}

/**
 * @param {string} toolName
 * @param {Record<string, any>} [parameters]
 */
export function formatToolActivity(toolName, parameters = {}) {
  /** @type {Record<string, any>} */
  const p = parameters && typeof parameters === "object" ? parameters : {};
  const name = String(toolName || "tool");

  if (name === "read_file") {
    return `Read \`${cleanRepoPath(p.file_path || p.path || "file")}\``;
  }
  if (name === "read_many_files") {
    const paths = Array.isArray(p.paths) ? p.paths.slice(0, 2).map(cleanRepoPath).join(", ") : "files";
    return `Read \`${paths}\``;
  }
  if (name === "write_file") {
    return `Write \`${cleanRepoPath(p.file_path || p.path || "file")}\``;
  }
  if (name === "replace" || name === "edit_file") {
    return `Edit \`${cleanRepoPath(p.file_path || p.path || "file")}\``;
  }
  if (name === "run_shell_command") {
    return `Run \`${truncateText(p.command || "command", 60)}\``;
  }
  if (name === "list_directory" || name === "glob") {
    return `Explore \`${cleanRepoPath(p.path || p.dir_path || p.pattern || ".")}\``;
  }
  if (name === "grep_search" || name === "search_file_content") {
    return `Search \`${truncateText(p.pattern || p.query || "", 40)}\``;
  }
  return `Tool \`${name}\``;
}

/**
 * @param {string} toolName
 * @param {Record<string, any>} [parameters]
 */
export function inferToolHint(toolName, parameters = {}) {
  /** @type {Record<string, any>} */
  const p = parameters && typeof parameters === "object" ? parameters : {};
  const name = String(toolName || "");
  const rawPath = p.file_path || p.path || (Array.isArray(p.paths) ? p.paths[0] : "") || "";
  const relPath = cleanRepoPath(rawPath);

  if (name === "read_file" || name === "read_many_files") {
    if (/(?:SKILL\.md|AGENTS\.md|PROJECT_SPEC\.md)$/i.test(relPath)) {
      return "Reading studio guidelines & skills";
    }
    if (/^(?:lib\/studio|sketches|sequences|ideas)\//.test(relPath)) {
      return "Exploring existing studio pieces & primitives";
    }
    return "Reading repository files";
  }
  if (name === "list_directory" || name === "glob" || name === "grep_search" || name === "search_file_content") {
    return "Exploring the repository";
  }
  if (name === "write_file" || name === "replace" || name === "edit_file") {
    if (/SPEC\.md$/i.test(relPath)) {
      return "Drafting SPEC.md";
    }
    if (/^ideas\//.test(relPath)) {
      return "Drafting idea documentation";
    }
    if (/\.rb$/i.test(relPath)) {
      return "Writing Ruby sketch/sequence code";
    }
    return "Updating repository files";
  }
  if (name === "run_shell_command") {
    const cmd = String(p.command || "");
    if (/rubocop/i.test(cmd)) {
      return "Linting Ruby code with RuboCop";
    }
    if (/\b(?:export|preview-sequence|build-site)\b/i.test(cmd)) {
      return "Exporting & verifying preview output";
    }
    if (/fetch-font/i.test(cmd)) {
      return "Fetching font assets";
    }
    return "Running verification command";
  }
  return null;
}

export function createGeminiStreamParser({ onEvent }) {
  let buffer = "";

  function processLine(line) {
    const trimmed = line.trim();
    if (!trimmed.startsWith("{")) return;
    try {
      const parsed = JSON.parse(trimmed);
      if (parsed && typeof parsed === "object") {
        onEvent(parsed);
      }
    } catch {
      // Ignore non-JSON or malformed lines
    }
  }

  return {
    push(chunk) {
      buffer += String(chunk ?? "");
      let idx = buffer.indexOf("\n");
      while (idx !== -1) {
        const line = buffer.slice(0, idx);
        buffer = buffer.slice(idx + 1);
        processLine(line);
        idx = buffer.indexOf("\n");
      }
    },
    flush() {
      if (buffer.trim()) {
        processLine(buffer);
      }
      buffer = "";
    }
  };
}

export class StatusTracker {
  constructor({
    command,
    model = null,
    startedAtMs = Date.now(),
    logUrl = null,
    onUpdate = null,
    minUpdateIntervalMs = 8000,
    maxVisibleStatusLines = 15
  }) {
    this.command = command;
    this.model = model;
    this.startedAtMs = startedAtMs;
    this.logUrl = logUrl;
    this.onUpdate = onUpdate;
    this.minUpdateIntervalMs = minUpdateIntervalMs;
    this.maxVisibleStatusLines = maxVisibleStatusLines;
    this.completedSteps = [];
    this.currentStep = null;
    this.activities = [];
    this.statusHistory = [];
    this.hasExplicitStatus = false;
    this.stepToolCalls = 0;
    this.totalToolCalls = 0;
    this.lastFlushAtMs = 0;
    this.pendingFlushTimer = null;
    this.heartbeatTimer = null;
    this.flushing = Promise.resolve();
  }

  completeActiveStatus(now = Date.now()) {
    const last = this.statusHistory.at(-1);
    if (last && last.completedAtMs == null) {
      last.completedAtMs = now;
    }
  }

  setStatus(text, { source = "agent" } = {}, now = Date.now()) {
    const clean = truncateText(text, 120);
    if (!clean) return;
    if (source === "hint" && this.hasExplicitStatus) return;
    if (source === "agent") {
      this.hasExplicitStatus = true;
    }
    const last = this.statusHistory.at(-1);
    if (last && last.completedAtMs == null && last.text === clean) return;
    if (last && last.completedAtMs == null) {
      last.completedAtMs = now;
    }
    this.statusHistory.push({
      text: clean,
      source,
      startedAtMs: now,
      completedAtMs: null
    });
    this.flushThrottled(now);
  }

  render(now = Date.now()) {
    const headerModel = this.model ? ` (\`${this.model}\`)` : "";
    const lines = [`${STATUS_COMMENT_PREFIX} — \`${this.command}\`${headerModel}`, ""];

    if (this.statusHistory.length > 0) {
      const hiddenCount = Math.max(0, this.statusHistory.length - this.maxVisibleStatusLines);
      if (hiddenCount > 0) {
        lines.push(`_…and ${hiddenCount} earlier update${hiddenCount === 1 ? "" : "s"}_`);
      }
      for (const entry of this.statusHistory.slice(-this.maxVisibleStatusLines)) {
        if (entry.completedAtMs != null) {
          const dur = formatDuration(Math.max(0, entry.completedAtMs - entry.startedAtMs));
          lines.push(`- ✓ ${entry.text} (\`${dur}\`)`);
        } else {
          lines.push(`- 💭 _${entry.text}_`);
        }
      }
      lines.push("");
    }

    for (const step of this.completedSteps) {
      lines.push(`- ✅ ${step.label} (\`${formatDuration(step.durationMs)}\`)`);
    }
    if (this.currentStep) {
      const stepElapsed = formatDuration(now - this.currentStep.startedAtMs);
      const toolSuffix =
        this.stepToolCalls > 0 ? ` · ${this.stepToolCalls} tool${this.stepToolCalls === 1 ? "" : "s"}` : "";
      lines.push(`- 🔄 ${this.currentStep.label} (\`${stepElapsed}\` elapsed${toolSuffix})`);

      for (const act of this.activities.slice(-6)) {
        const icon = act.status === "success" ? "✅" : act.status === "error" ? "⚠️" : "🔄";
        const suffix = act.status === "running" ? "…" : "";
        lines.push(`  - ${icon} ${act.label}${suffix}`);
      }
    }

    const totalElapsed = formatDuration(now - this.startedAtMs);
    const footerParts = [`Elapsed: ${totalElapsed}`];
    if (this.logUrl) {
      footerParts.push(`[Live Cloud Run logs](${this.logUrl})`);
    }
    lines.push("", `_${footerParts.join(" · ")}_`);
    return lines.join("\n");
  }

  formatStatusTrace(now = Date.now()) {
    if (this.statusHistory.length === 0) return "";
    const count = this.statusHistory.length;
    const itemLines = this.statusHistory.map((entry) => {
      const endMs = entry.completedAtMs ?? now;
      const dur = formatDuration(Math.max(0, endMs - entry.startedAtMs));
      return `- ✓ ${entry.text} (\`${dur}\`)`;
    });
    return [
      "<details>",
      `<summary>💭 Agent status history (${count} update${count === 1 ? "" : "s"})</summary>`,
      "",
      ...itemLines,
      "",
      "</details>"
    ].join("\n");
  }

  formatFinalTiming(now = Date.now(), { includeModel = Boolean(this.model) } = {}) {
    const parts = [`Completed in ${formatDuration(now - this.startedAtMs)}`];
    if (includeModel && this.model) {
      parts.push(`\`${this.model}\``);
    }
    if (this.totalToolCalls > 0) {
      parts.push(`${this.totalToolCalls} tool call${this.totalToolCalls === 1 ? "" : "s"}`);
    }
    return `_${parts.join(" · ")}_`;
  }

  async flush(now = Date.now()) {
    if (!this.onUpdate) return;
    if (this.pendingFlushTimer) {
      clearTimeout(this.pendingFlushTimer);
      this.pendingFlushTimer = null;
    }
    this.lastFlushAtMs = now;
    const body = this.render(now);
    this.flushing = this.flushing.then(() => this.onUpdate(body)).catch(() => {});
    await this.flushing;
  }

  flushThrottled(now = Date.now()) {
    if (!this.onUpdate) return;
    const sinceLast = now - this.lastFlushAtMs;
    if (sinceLast >= this.minUpdateIntervalMs) {
      void this.flush(now);
      return;
    }
    if (!this.pendingFlushTimer) {
      const waitMs = Math.max(50, this.minUpdateIntervalMs - sinceLast);
      this.pendingFlushTimer = setTimeout(() => {
        this.pendingFlushTimer = null;
        void this.flush(Date.now());
      }, waitMs);
      if (typeof this.pendingFlushTimer.unref === "function") {
        this.pendingFlushTimer.unref();
      }
    }
  }

  recordToolUse({ toolId, toolName, parameters }, now = Date.now()) {
    this.stepToolCalls += 1;
    this.totalToolCalls += 1;
    this.activities.push({
      id: toolId || String(this.totalToolCalls),
      label: formatToolActivity(toolName, parameters),
      status: "running"
    });
    if (!this.hasExplicitStatus) {
      const hint = inferToolHint(toolName, parameters);
      if (hint) {
        this.setStatus(hint, { source: "hint" }, now);
      }
    }
    this.flushThrottled(now);
  }

  recordToolResult({ toolId, status }, now = Date.now()) {
    const finalStatus = status === "error" ? "error" : "success";
    let target = toolId ? [...this.activities].reverse().find((a) => a.id === toolId) : null;
    if (!target) {
      target = [...this.activities].reverse().find((a) => a.status === "running");
    }
    if (target) {
      target.status = finalStatus;
      this.flushThrottled(now);
    }
  }

  async startStep(label, now = Date.now()) {
    this.completeActiveStatus(now);
    this.hasExplicitStatus = false;
    if (this.currentStep) {
      const toolSuffix =
        this.stepToolCalls > 0 ? ` · ${this.stepToolCalls} tool${this.stepToolCalls === 1 ? "" : "s"}` : "";
      this.completedSteps.push({
        label: `${this.currentStep.label}${toolSuffix}`,
        durationMs: Math.max(0, now - this.currentStep.startedAtMs)
      });
    }
    this.currentStep = { label, startedAtMs: now };
    this.activities = [];
    this.stepToolCalls = 0;
    await this.flush(now);
  }

  startHeartbeat(intervalMs = 25000) {
    this.stopHeartbeat();
    if (!this.onUpdate) return;
    this.heartbeatTimer = setInterval(() => {
      void this.flush(Date.now());
    }, intervalMs);
    if (typeof this.heartbeatTimer.unref === "function") {
      this.heartbeatTimer.unref();
    }
  }

  stopHeartbeat() {
    if (this.heartbeatTimer) {
      clearInterval(this.heartbeatTimer);
      this.heartbeatTimer = null;
    }
    if (this.pendingFlushTimer) {
      clearTimeout(this.pendingFlushTimer);
      this.pendingFlushTimer = null;
    }
  }
}

export function buildCloudRunLogUrl({
  projectId = undefined,
  region = "us-central1",
  serviceName = undefined,
  deliveryId = undefined,
  jobName = undefined,
  executionName = undefined
} = {}) {
  if (!projectId) return null;
  if (serviceName) {
    const queryParts = [
      'resource.type="cloud_run_revision"',
      `resource.labels.service_name="${serviceName}"`,
      `resource.labels.location="${region}"`
    ];
    if (deliveryId) {
      queryParts.push(`jsonPayload.deliveryId="${deliveryId}"`);
    }
    const query = encodeURIComponent(queryParts.join("\n"));
    return `https://console.cloud.google.com/logs/query;query=${query}?project=${encodeURIComponent(projectId)}`;
  }
  if (!executionName && !jobName) return null;
  if (executionName) {
    return `https://console.cloud.google.com/run/jobs/executions/details/${encodeURIComponent(region)}/${encodeURIComponent(executionName)}/logs?project=${encodeURIComponent(projectId)}`;
  }
  return `https://console.cloud.google.com/run/jobs/details/${encodeURIComponent(region)}/${encodeURIComponent(jobName)}/logs?project=${encodeURIComponent(projectId)}`;
}
