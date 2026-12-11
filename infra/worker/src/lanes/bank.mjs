import fs from "node:fs";
import path from "node:path";

import { runGeminiWithSession } from "../gemini.mjs";
import { commitAndPush, detectChangedFiles, runCmd } from "../git.mjs";
import { createPullRequest, findOpenPrForBranch } from "../github.mjs";
import { formatTurnFooter, stripTrailingUxFooter } from "../prompts.mjs";
import { resolveSessionKey } from "../sessions.mjs";
import { readMarkdownH1 } from "./build.mjs";

/**
 * Formats a readable PR title for `/bank` from the created/updated idea doc under `ideas/`,
 * falling back to the cleaned issue title.
 *
 * @param {{ repoDir: string, changedFiles: string[], issue?: { title?: string }, issueNumber: number }} params
 */
export function resolveBankPrTitle({ repoDir, changedFiles, issue, issueNumber }) {
  const ideaDoc = changedFiles.find(
    (f) => /^ideas\/(?!README\.md$)[^/]+\/.+\.md$/.test(f) && fs.existsSync(path.join(repoDir, f))
  );

  if (ideaDoc) {
    const h1 = readMarkdownH1(path.join(repoDir, ideaDoc));
    const docTitle = h1 || path.basename(ideaDoc, ".md");
    return `docs(ideas): ${docTitle}`;
  }

  const cleanIssueTitle = String(issue?.title ?? "")
    .replace(/^\[Concept\]\s*/i, "")
    .trim();
  return `docs(ideas): ${cleanIssueTitle || `Concept #${issueNumber}`}`;
}

export async function runBankLane({
  repoSlug,
  token,
  issueNumber,
  commentId,
  statusCommentId,
  bankKind,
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
  const bankBranch = `agent/bank-issue-${issueNumber}`;
  await runCmd("git", ["checkout", "-B", bankBranch], { cwd: repoDir });
  const sessionKey = resolveSessionKey({ issueNumber });
  const summary = await runGeminiWithSession({
    sessionsBucket,
    sessionKey,
    resetSession,
    mode: "bank",
    bankKind,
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

  await tracker.startStep(`Pushing branch ${bankBranch} & opening PR`);
  const { committed } = await commitAndPush({
    repoDir,
    branch: bankBranch,
    message: `docs(ideas): bank concept from #${issueNumber}`,
    forceWithLease: true
  });
  if (!committed) {
    throw new Error("`/bank` produced no changes under `ideas/`.");
  }

  let pr = await findOpenPrForBranch({ repoSlug, branch: bankBranch, token });
  if (!pr) {
    const changedFiles = detectChangedFiles(repoDir);
    pr = await createPullRequest({
      repoSlug,
      title: resolveBankPrTitle({ repoDir, changedFiles, issue, issueNumber }),
      head: bankBranch,
      base: "main",
      body: `Closes #${issueNumber}\n\nBanked from Issue #${issueNumber} via \`/bank\`.`,
      draft: false,
      token
    });
  }

  const commentBody = [
    stripTrailingUxFooter(summary) || `Banked concept from #${issueNumber} into \`ideas/\`.`,
    "",
    `**PR:** ${pr.html_url}`,
    "",
    formatTurnFooter({
      summaryBullets: [
        `Committed concept markdown under \`ideas/\` on branch \`${bankBranch}\`.`,
        `Opened PR #${pr.number} (\`Closes #${issueNumber}\`).`
      ],
      options: [
        `Merge PR #${pr.number} when ready to archive the idea and close this issue.`,
        "Or comment `/build sketch` or `/build sequence` here to build code now instead."
      ]
    })
  ].join("\n");
  await publishFinalReply({ targetIssueNumber: issueNumber, body: commentBody, replaceStatus: true });
}
