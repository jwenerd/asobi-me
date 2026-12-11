/**
 * Builds the JSON request payload sent to `POST /run` on the private Cloud Run worker service.
 *
 * @param {{
 *   eventName: string,
 *   decision: Record<string, any>,
 *   installationId?: string | number,
 *   deliveryId?: string,
 *   statusCommentId?: number | null,
 *   dispatchedAtMs: number
 * }} params
 */
export function buildWorkerTaskPayload({
  eventName,
  decision,
  installationId,
  deliveryId,
  statusCommentId,
  dispatchedAtMs
}) {
  return {
    eventName: String(eventName || ""),
    jobType: String(decision.jobType || "concept"),
    command: String(decision.command || ""),
    buildTarget: String(decision.buildTarget || ""),
    bankKind: String(decision.bankKind || ""),
    skillName: String(decision.skillName || ""),
    modelOverride: String(decision.modelOverride || ""),
    resetSession: Boolean(decision.resetSession),
    issueNumber: decision.issueNumber ? Number(decision.issueNumber) : 0,
    prNumber: decision.prNumber ? Number(decision.prNumber) : null,
    commentId: decision.commentId ? Number(decision.commentId) : null,
    branch: String(decision.branch || ""),
    installationId: installationId != null ? String(installationId) : "",
    deliveryId: String(deliveryId || ""),
    statusCommentId: statusCommentId != null ? Number(statusCommentId) : null,
    dispatchedAtMs: Number(dispatchedAtMs) || Date.now()
  };
}

/**
 * Builds the Cloud Tasks `createTask` request targeting a private Cloud Run worker service
 * with OIDC authentication and a per-lane HTTP dispatch deadline.
 *
 * @param {{
 *   queuePath: string,
 *   serviceUrl: string,
 *   webhookSaEmail: string,
 *   payload: Record<string, unknown>,
 *   dispatchDeadlineSec: number
 * }} params
 */
export function buildCloudTaskRequest({ queuePath, serviceUrl, webhookSaEmail, payload, dispatchDeadlineSec }) {
  const normalizedUrl = String(serviceUrl).replace(/\/+$/, "");
  return {
    parent: queuePath,
    task: {
      httpRequest: {
        httpMethod: /** @type {"POST"} */ ("POST"),
        url: `${normalizedUrl}/run`,
        headers: {
          "Content-Type": "application/json"
        },
        body: Buffer.from(JSON.stringify(payload), "utf8").toString("base64"),
        oidcToken: {
          serviceAccountEmail: webhookSaEmail,
          audience: normalizedUrl
        }
      },
      dispatchDeadline: {
        seconds: dispatchDeadlineSec
      }
    }
  };
}
