import fs from "node:fs";
import path from "node:path";

import { uploadDirectory } from "../gcs.mjs";
import { runGeminiWithSession } from "../gemini.mjs";
import {
  checkoutOrCreateBranch,
  commitAndPush,
  detectChangedFiles,
  detectDirtyFiles,
  detectPieceFromPaths,
  runCmd,
  runCmdResult
} from "../git.mjs";
import {
  addLabels,
  createPullRequest,
  findOpenPrForBranch,
  getPullRequest,
  removeLabel,
  updatePullRequest
} from "../github.mjs";
import { formatTurnFooter, stripTrailingUxFooter } from "../prompts.mjs";
import { rasterizeSvgToPng } from "../rasterize_png.mjs";
import { resolveSessionKey } from "../sessions.mjs";

export function readMarkdownH1(filePath) {
  if (!filePath || !fs.existsSync(filePath)) {
    return "";
  }
  const content = fs.readFileSync(filePath, "utf8");
  const match = content.match(/^\s*#\s+(.+?)\s*$/m);
  if (!match) return "";
  return match[1].replace(/\s+#+\s*$/, "").trim();
}

/**
 * Formats a readable PR title from the piece's SPEC.md H1 heading, falling back to `piece.slug`.
 *
 * @param {{ repoDir: string, piece: { kind: string, slug: string } }} params
 */
export function resolveBuildPrTitle({ repoDir, piece }) {
  const prefix = piece.kind === "sequence" ? "Sequence" : "Sketch";
  const dir = piece.kind === "sequence" ? "sequences" : "sketches";
  const specPath = path.join(repoDir, dir, piece.slug, "SPEC.md");
  const rawH1 = readMarkdownH1(specPath);

  if (!rawH1) {
    return `${prefix}: ${piece.slug}`;
  }

  const slugNumMatch = piece.slug.match(/^(\d+)-/);
  let title = rawH1;
  if (slugNumMatch && !/^\d+\b/.test(title)) {
    title = `${slugNumMatch[1]} — ${title}`;
  }

  if (title.length > 100) {
    title = `${title.slice(0, 99).trimEnd()}…`;
  }

  return `${prefix}: ${title}`;
}

export function extractRubocopSummary(output) {
  const lines = String(output ?? "")
    .split(/\r?\n/)
    .map((l) => l.trim())
    .filter(Boolean);
  for (let i = lines.length - 1; i >= 0; i -= 1) {
    if (/\d+\s+files?\s+inspected/i.test(lines[i])) {
      return lines[i];
    }
  }
  return "";
}

export async function runRubocopAutoFormat({ files, cwd, runResultImpl = runCmdResult, warn = console.warn }) {
  if (!Array.isArray(files) || files.length === 0) {
    return { files: [], exitCode: 0, remainingOffenses: false, summary: "" };
  }

  const args = ["exec", "rubocop", "-a", "--force-exclusion", ...files];
  const { code, stdout, stderr } = await runResultImpl("bundle", args, { cwd });
  const combinedOutput = [stdout, stderr].filter(Boolean).join("\n").trim();
  const summary = extractRubocopSummary(combinedOutput);

  if (code === 0) {
    return { files, exitCode: 0, remainingOffenses: false, summary };
  }
  if (code === 1) {
    warn(
      `RuboCop auto-format finished with remaining non-autocorrectable offenses (${summary || "exit 1"}):\n${combinedOutput}`
    );
    return { files, exitCode: 1, remainingOffenses: true, summary };
  }
  throw new Error(`bundle ${args.join(" ")} failed (${code}):\n${stderr || stdout}`);
}

export function buildInitialPrBody({ issueNumber, body }) {
  const header = `Closes #${issueNumber}\n\nGenerated from Issue #${issueNumber}.`;
  const cleanBody = String(body ?? "").trim();
  if (!cleanBody) return header;
  return `${header}\n\n---\n\n${cleanBody}`;
}

export async function publishBuildOutcome({
  createdPr,
  prNumberEnv,
  repoSlug,
  issueNumber,
  prNum,
  prUrl,
  branch,
  pieceSlug,
  previewUrl,
  prComment,
  token,
  formatFinalReply = ({ body }) => body,
  publishFinalReply,
  updatePullRequestImpl = updatePullRequest,
  removeLabelImpl = removeLabel,
  addLabelsImpl = addLabels
}) {
  if (createdPr) {
    const prBody = buildInitialPrBody({
      issueNumber,
      body: formatFinalReply({ body: prComment })
    });
    await updatePullRequestImpl({ repoSlug, prNumber: prNum, body: prBody, token });
  } else {
    await publishFinalReply({
      targetIssueNumber: prNum,
      body: prComment,
      replaceStatus: Boolean(prNumberEnv)
    });
  }

  if (!prNumberEnv) {
    await removeLabelImpl({ repoSlug, issueNumber, label: "agent:concept", token });
    await addLabelsImpl({ repoSlug, issueNumber, labels: ["agent:built"], token });
    const issueLinkComment = [
      `Draft PR opened for \`${pieceSlug}\`: ${prUrl}`,
      "",
      `**Interactive Preview:** ${previewUrl}`,
      "",
      formatTurnFooter({
        summaryBullets: [
          `Created branch \`${branch}\` and Draft PR #${prNum}.`,
          "Swapped label `agent:concept` → `agent:built`."
        ],
        options: [
          `Continue iterating directly in PR #${prNum}.`,
          "Merge the Draft PR when ready to close this Issue and deploy to GitHub Pages."
        ]
      })
    ].join("\n");
    await publishFinalReply({
      targetIssueNumber: issueNumber,
      body: issueLinkComment,
      replaceStatus: true
    });
  }
}

export async function runBuildLane({
  repoSlug,
  token,
  issueNumber,
  prNumberEnv,
  commentId,
  statusCommentId,
  command,
  skillName,
  buildTarget,
  previewBucket,
  sessionsBucket,
  resetSession,
  agentBranch = "",
  issue,
  loadComments,
  attachmentPaths,
  triggerSource,
  triggerBody,
  repoDir,
  siteOutDir,
  model,
  attachmentDirs,
  tracker,
  formatFinalReply = null,
  publishFinalReply
}) {
  let activePr = prNumberEnv ? await getPullRequest({ repoSlug, prNumber: prNumberEnv, token }) : null;
  const branch = activePr?.head?.ref || agentBranch || process.env.AGENT_BRANCH || `agent/issue-${issueNumber}`;

  await checkoutOrCreateBranch({ repoDir, branch });

  let geminiSummary = "";
  let rubocopResult = { files: [], exitCode: 0, remainingOffenses: false, summary: "" };
  if (command !== "preview") {
    const existingChanged = detectChangedFiles(repoDir);
    const mode =
      command === "build" || command === "build_sketch" || command === "build_sequence"
        ? prNumberEnv
          ? "pr_iterate"
          : command
        : command === "skill"
          ? "skill"
          : "pr_iterate";
    const sessionKey = resolveSessionKey({
      issueNumber,
      prNumber: prNumberEnv,
      prHeadRef: activePr?.head?.ref || branch,
      prBody: activePr?.body || ""
    });

    geminiSummary = await runGeminiWithSession({
      sessionsBucket,
      sessionKey,
      resetSession,
      mode,
      skillName,
      buildTarget,
      issue,
      loadComments,
      attachmentPaths,
      triggerBody: triggerBody ?? triggerSource,
      triggerCommentId: commentId,
      statusCommentId,
      existingBranchFiles: existingChanged,
      repoDir,
      model,
      attachmentDirs,
      tracker
    });

    const dirtyRbFiles = detectDirtyFiles(repoDir).filter(
      (f) => f.endsWith(".rb") && fs.existsSync(path.join(repoDir, f))
    );
    if (dirtyRbFiles.length > 0) {
      await tracker.startStep(`Auto-formatting ${dirtyRbFiles.length} modified Ruby file(s) with RuboCop`);
      rubocopResult = await runRubocopAutoFormat({ files: dirtyRbFiles, cwd: repoDir });
    }

    const preCommitPiece = detectPieceFromPaths(detectChangedFiles(repoDir));
    const commitMsg = preCommitPiece
      ? `feat(studio): update ${preCommitPiece.slug} (#${issueNumber})`
      : `feat(studio): update from #${issueNumber}`;

    await tracker.startStep(`Committing & pushing branch ${branch}`);
    await commitAndPush({
      repoDir,
      branch,
      message: commitMsg
    });
  }

  const changedFiles = detectChangedFiles(repoDir);
  const piece = detectPieceFromPaths(changedFiles);
  if (!piece) {
    throw new Error("Could not detect modified sketch or sequence directory on branch.");
  }

  let createdPr = false;
  if (!activePr) {
    activePr = await findOpenPrForBranch({ repoSlug, branch, token });
  }
  if (!activePr) {
    activePr = await createPullRequest({
      repoSlug,
      title: resolveBuildPrTitle({ repoDir, piece }),
      head: branch,
      base: "main",
      body: buildInitialPrBody({ issueNumber, body: "" }),
      draft: true,
      token
    });
    createdPr = true;
  }

  const prNum = activePr.number;
  const prefix = `pr-previews/pr-${prNum}`;

  await tracker.startStep(`Building focused HTML preview & PNG thumbnail (${piece.slug})`);
  await runCmd("bundle", ["exec", "bin/build-site", "--only", piece.slug, "--out", siteOutDir], { cwd: repoDir });

  const svgRel =
    piece.kind === "sequence"
      ? path.join("sequences", piece.slug, "preview.svg")
      : path.join("sketches", piece.slug, "preview.svg");
  const svgPath = path.join(siteOutDir, svgRel);
  let thumbUrl = null;
  if (fs.existsSync(svgPath)) {
    const thumbLocal = path.join(siteOutDir, "preview-thumb.png");
    await rasterizeSvgToPng({ svgPath, outPngPath: thumbLocal });
  }

  await tracker.startStep("Uploading preview artifacts to GCS");
  let previewUrl = "(GCS bucket not configured)";
  if (previewBucket) {
    const uploaded = await uploadDirectory({ bucketName: previewBucket, localDir: siteOutDir, prefix });
    const pieceIndexPath =
      piece.kind === "sequence"
        ? `${prefix}/sequences/${piece.slug}/index.html`
        : `${prefix}/sketches/${piece.slug}/index.html`;
    const foundPiece = uploaded.uploaded.find((u) => u.objectPath === pieceIndexPath);
    previewUrl = foundPiece?.url || uploaded.indexUrl;
    const foundThumb = uploaded.uploaded.find((u) => u.objectPath === `${prefix}/preview-thumb.png`);
    thumbUrl = foundThumb?.url || null;
  }

  const prComment = [
    stripTrailingUxFooter(geminiSummary) || `Built and verified \`${piece.slug}\`.`,
    "",
    `**Interactive Preview:** ${previewUrl}`,
    thumbUrl ? `\n![Preview Thumbnail](${thumbUrl})` : "",
    "",
    formatTurnFooter({
      summaryBullets: [
        `Updated \`${piece.kind === "sequence" ? "sequences" : "sketches"}/${piece.slug}/\` on \`${branch}\`.`,
        ...(rubocopResult.files.length > 0
          ? [
              rubocopResult.remainingOffenses
                ? `Auto-formatted ${rubocopResult.files.length} modified Ruby file(s) with \`rubocop -a\` (non-autocorrectable lint warnings remain${rubocopResult.summary ? `: ${rubocopResult.summary}` : ""}).`
                : `Auto-formatted ${rubocopResult.files.length} modified Ruby file(s) with \`rubocop -a\`.`
            ]
          : []),
        `Published focused HTML preview & PNG thumbnail to \`${prefix}/\`.`
      ],
      options: [
        "Reply in this PR thread with visual/motion tweaks.",
        "Comment `/preview` to rebuild the HTML preview and PNG thumbnail.",
        "Prefix any reply with `/neon` for higher reasoning or `/fast` to use the faster model.",
        "Ready to publish? Mark Ready for Review and merge when satisfied."
      ]
    })
  ]
    .filter(Boolean)
    .join("\n");

  await publishBuildOutcome({
    createdPr,
    prNumberEnv,
    repoSlug,
    issueNumber,
    prNum,
    prUrl: activePr.html_url,
    branch,
    pieceSlug: piece.slug,
    previewUrl,
    prComment,
    token,
    formatFinalReply: formatFinalReply || (({ body }) => body),
    publishFinalReply
  });
}
