import { createAppJwt, createGitHubClient } from "../../shared/github.mjs";

const client = createGitHubClient({ userAgent: "asobi-agent-webhook" });

export { createAppJwt };

export const {
  addLabel,
  addLabels,
  addReaction,
  createComment,
  getInstallationToken,
  getPullRequest,
  removeLabel,
  updateComment
} = client;
