export const STATUS_COMMENT_PREFIX = "👀 **Working on it**";

/**
 * Renders the initial status comment posted by the webhook immediately before
 * dispatching a Cloud Run job. Matches `StatusTracker#render` in the worker.
 *
 * @param {{ label: string, jobType: string }} params
 * @returns {string}
 */
export function formatInitialStatusComment({ label, jobType }) {
  return [
    `${STATUS_COMMENT_PREFIX} — \`${label}\``,
    "",
    `- 🔄 Queued on Cloud Run (\`${jobType}\`)`,
    "",
    "_Starting worker — live updates begin automatically._"
  ].join("\n");
}
