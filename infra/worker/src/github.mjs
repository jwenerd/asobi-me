import { createAppJwt, createGitHubClient } from "../../shared/github.mjs";

const client = createGitHubClient({ userAgent: "asobi-agent-worker" });

export { createAppJwt };

export const {
  addLabel,
  addLabels,
  addReaction,
  createComment,
  createPullRequest,
  deleteComment,
  findOpenPrForBranch,
  getComment,
  getInstallationToken,
  getIssue,
  getPullRequest,
  listIssueComments,
  removeLabel,
  swapReaction,
  updateComment,
  updatePullRequest
} = client;
