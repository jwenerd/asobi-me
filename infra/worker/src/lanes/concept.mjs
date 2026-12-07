import { runGeminiWithSession } from "../gemini.mjs";
import { ensureUxFooter } from "../prompts.mjs";
import { resolveSessionKey } from "../sessions.mjs";

export async function runConceptLane({
  issueNumber,
  command,
  skillName,
  buildTarget,
  sessionsBucket,
  resetSession,
  issue,
  comments,
  attachmentPaths,
  triggerSource,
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
    comments,
    attachmentPaths,
    triggerBody: triggerSource,
    repoDir,
    model,
    attachmentDirs,
    tracker
  });
  const finalReply = ensureUxFooter(rawReply, { isConcept: true, issueNumber });
  await publishFinalReply({ targetIssueNumber: issueNumber, body: finalReply, replaceStatus: true });
}
