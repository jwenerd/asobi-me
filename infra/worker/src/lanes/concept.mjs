import { runGeminiWithSession } from "../gemini.mjs";
import { ensureUxFooter } from "../prompts.mjs";
import { resolveSessionKey } from "../sessions.mjs";

export async function runConceptLane({
  issueNumber,
  commentId,
  statusCommentId,
  command,
  skillName,
  buildTarget,
  sessionsBucket,
  resetSession,
  issue,
  loadComments,
  attachmentPaths,
  triggerSource,
  triggerBody,
  repoDir,
  model,
  attachmentDirs,
  tracker,
  publishFinalReply
}) {
  const sessionKey = resolveSessionKey({ issueNumber });
  const rawReply = await runGeminiWithSession({
    sessionsBucket,
    sessionKey,
    resetSession,
    mode: command === "skill" ? "skill" : "concept",
    skillName,
    buildTarget,
    issue,
    loadComments,
    attachmentPaths,
    triggerBody: triggerBody ?? triggerSource,
    triggerCommentId: commentId,
    statusCommentId,
    repoDir,
    model,
    attachmentDirs,
    tracker
  });
  const finalReply = ensureUxFooter(rawReply, { issueNumber });
  await publishFinalReply({ targetIssueNumber: issueNumber, body: finalReply, replaceStatus: true });
}
