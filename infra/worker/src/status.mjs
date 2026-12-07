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

export class StatusTracker {
  constructor({ command, model = null, startedAtMs = Date.now(), logUrl = null, onUpdate = null }) {
    this.command = command;
    this.model = model;
    this.startedAtMs = startedAtMs;
    this.logUrl = logUrl;
    this.onUpdate = onUpdate;
    this.completedSteps = [];
    this.currentStep = null;
    this.heartbeatTimer = null;
    this.flushing = Promise.resolve();
  }

  render(now = Date.now()) {
    const headerModel = this.model ? ` (\`${this.model}\`)` : "";
    const lines = [`👀 **Working on it** — \`${this.command}\`${headerModel}`, ""];

    for (const step of this.completedSteps) {
      lines.push(`- ✅ ${step.label} (\`${formatDuration(step.durationMs)}\`)`);
    }
    if (this.currentStep) {
      const stepElapsed = formatDuration(now - this.currentStep.startedAtMs);
      lines.push(`- 🔄 ${this.currentStep.label} (\`${stepElapsed}\` elapsed)`);
    }

    const totalElapsed = formatDuration(now - this.startedAtMs);
    const footerParts = [`Elapsed: ${totalElapsed}`];
    if (this.logUrl) {
      footerParts.push(`[Live Cloud Run logs](${this.logUrl})`);
    }
    lines.push("", `_${footerParts.join(" · ")}_`);
    return lines.join("\n");
  }

  formatFinalTiming(now = Date.now(), { includeModel = Boolean(this.model) } = {}) {
    const total = formatDuration(now - this.startedAtMs);
    return includeModel && this.model
      ? `_Completed in ${total} · \`${this.model}\`_`
      : `_Completed in ${total}_`;
  }

  async flush(now = Date.now()) {
    if (!this.onUpdate) return;
    const body = this.render(now);
    this.flushing = this.flushing
      .then(() => this.onUpdate(body))
      .catch(() => {});
    await this.flushing;
  }

  async startStep(label, now = Date.now()) {
    if (this.currentStep) {
      this.completedSteps.push({
        label: this.currentStep.label,
        durationMs: Math.max(0, now - this.currentStep.startedAtMs)
      });
    }
    this.currentStep = { label, startedAtMs: now };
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
  }
}
