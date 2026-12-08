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
  runCmd
} from "../git.mjs";
import {
  addLabels,
  createPullRequest,
  findOpenPrForBranch,
  getPullRequest,
  removeLabel
} from "../github.mjs";
import { formatTurnFooter, stripTrailingUxFooter } from "../prompts.mjs";
import { rasterizeSvgToPng } from "../rasterize_png.mjs";
import { resolveSessionKey } from "../sessions.mjs";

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
  publishFinalReply
}) {
  let activePr = prNumberEnv ? await getPullRequest({ repoSlug, prNumber: prNumberEnv, token }) : null;
  const branch = activePr?.head?.ref || process.env.AGENT_BRANCH || `agent/issue-${issueNumber}`;

  await checkoutOrCreateBranch({ repoDir, branch });

  let geminiSummary = "";
  let lintedRbFiles = [];
  if (command !== "preview") {
    const existingChanged = detectChangedFiles(repoDir);
    const mode = command === "build_sketch" || command === "build_sequence"
      ? command
      : (command === "skill" ? "skill" : "pr_iterate");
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

    const dirtyRbFiles = detectDirtyFiles(repoDir)
      .filter((f) => f.endsWith(".rb") && fs.existsSync(path.join(repoDir, f)));
    if (dirtyRbFiles.length > 0) {
      await tracker.startStep(`Running RuboCop on ${dirtyRbFiles.length} modified Ruby file(s)`);
      await runCmd("bundle", ["exec", "bin/rubocop", "-a", ...dirtyRbFiles], { cwd: repoDir });
      lintedRbFiles = dirtyRbFiles;
    }

    await tracker.startStep(`Committing & pushing branch ${branch}`);
    await commitAndPush({
      repoDir,
      branch,
      message: `feat(studio): update from #${issueNumber}`
    });
  }

  const changedFiles = detectChangedFiles(repoDir);
  const piece = detectPieceFromPaths(changedFiles);
  if (!piece) {
    throw new Error("Could not detect modified sketch or sequence directory on branch.");
  }

  if (!activePr) {
    activePr = await findOpenPrForBranch({ repoSlug, branch, token });
  }
  if (!activePr) {
    const cleanTitle = issue.title.replace(/^\[Concept\]\s*/i, "").trim() || piece.slug;
    activePr = await createPullRequest({
      repoSlug,
      title: `${piece.kind === "sequence" ? "Sequence" : "Sketch"}: ${cleanTitle}`,
      head: branch,
      base: "main",
      body: `Closes #${issueNumber}\n\nGenerated from Issue #${issueNumber}.`,
      draft: true,
      token
    });
  }

  const prNum = activePr.number;
  const prefix = `pr-previews/pr-${prNum}`;

  await tracker.startStep(`Building focused HTML preview & PNG thumbnail (${piece.slug})`);
  await runCmd("bundle", ["exec", "bin/build-site", "--only", piece.slug, "--out", siteOutDir], { cwd: repoDir });

  const svgRel = piece.kind === "sequence"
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
    const pieceIndexPath = piece.kind === "sequence"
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
        ...(lintedRbFiles.length > 0
          ? [`Linted ${lintedRbFiles.length} modified Ruby file(s) with \`bin/rubocop -a\`.`]
          : []),
        `Published focused HTML preview & PNG thumbnail to \`${prefix}/\`.`
      ],
      options: [
        "Reply in this PR thread with visual/motion tweaks.",
        "Comment `/preview` to rebuild the HTML preview and PNG thumbnail.",
        "Prefix any reply with `/fast` to use the faster model.",
        "Ready to publish? Mark Ready for Review and merge when satisfied."
      ]
    })
  ].filter(Boolean).join("\n");

  await publishFinalReply({
    targetIssueNumber: prNum,
    body: prComment,
    replaceStatus: Boolean(prNumberEnv)
  });

  if (!prNumberEnv) {
    await removeLabel({ repoSlug, issueNumber, label: "agent:concept", token });
    await addLabels({ repoSlug, issueNumber, labels: ["agent:built"], token });
    const issueLinkComment = [
      `Draft PR opened for \`${piece.slug}\`: ${activePr.html_url}`,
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
