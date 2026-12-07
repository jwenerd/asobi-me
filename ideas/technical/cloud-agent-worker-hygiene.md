# Cloud Agent Worker & Webhook Hygiene

- **Status**: In Progress (Steps A & C shipped; Step B optional follow-up)
- **Scope**: Cloud Infra (`infra/worker/`, `infra/webhook/`, `infra/deploy/terraform/`)
- **Unlocks**: Faster GCS session/preview transfers, safe handling of long (>100 comment) GitHub threads, better cross-mode Gemini prompt cache hits, and zero copy-paste drift between webhook and worker

## Completed (Steps A & C)

- [x] Direct `getComment(commentId)` + paginated, lazy `listIssueComments` (only called on fresh/fallback turns, skipped on `--resume`).
- [x] Shared GCS `getDefaultStorage()` singleton + bounded-concurrency (`6`) `uploadDirectory` / `downloadDirectory`.
- [x] Cross-mode static prefix ordering in `infra/worker/src/prompts.mjs` (`AGENTS.md` placed ahead of lane `Skills:`).
- [x] Dead-code sweep (`CDPClient.events`, `ensureUxFooter` unused branch, `decision.triggerBody`, `runCmd` unused `input`, legacy `/tmp/asobi-work-` regex, unused `PREVIEW_BUCKET` on `asobi-concept-job`).
- [x] Added `bundle exec rake test:infra` task to run webhook + worker Node.js unit test suites.

---

## Remaining Optional Follow-Up (Step B)

- **Unify Duplicated Webhook / Worker Utilities (`infra/shared/`)**:
  - `parseSlashCommands` is duplicated in `infra/webhook/src/router.mjs` and `infra/worker/src/commands.mjs`.
  - GitHub App JWT + `ghFetch` + API helpers are duplicated (~90% identical) in `infra/webhook/src/github.mjs` and `infra/worker/src/github.mjs` (`removeLabel` 404 handling and `addLabel` vs `addLabels`).
  - Initial status comment Markdown is hand-built in `infra/webhook/index.mjs` while `StatusTracker` owns updates in `infra/worker/src/status.mjs`.
  - Requires staging `infra/shared/` into both Dockerfiles and Terraform's `data "archive_file" "webhook_zip"` build step.
