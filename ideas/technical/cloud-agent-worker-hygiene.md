# Cloud Agent Worker & Webhook Hygiene

- **Status**: Completed (Steps A, B & C + JS Hygiene shipped)
- **Scope**: Cloud Infra (`infra/shared/`, `infra/worker/`, `infra/webhook/`, `infra/deploy/terraform/`)
- **Unlocks**: Faster GCS session/preview transfers, safe handling of long (>100 comment) GitHub threads, better cross-mode Gemini prompt cache hits, zero copy-paste drift between webhook and worker, and automated JS lint/format/typecheck hygiene

## Completed

- [x] Direct `getComment(commentId)` + paginated, lazy `listIssueComments` (only called on fresh/fallback turns, skipped on `--resume`).
- [x] Shared GCS `getDefaultStorage()` singleton + bounded-concurrency (`6`) `uploadDirectory` / `downloadDirectory`.
- [x] Cross-mode static prefix ordering in `infra/worker/src/prompts.mjs` (`AGENTS.md` placed ahead of lane `Skills:`).
- [x] Dead-code sweep (`CDPClient.events`, `ensureUxFooter` unused branch, `decision.triggerBody`, `runCmd` unused `input`, legacy `/tmp/asobi-work-` regex, unused `PREVIEW_BUCKET` on `asobi-concept-job`).
- [x] Added `bundle exec rake test:infra` task to run shared + webhook + worker Node.js unit test suites.
- [x] Unified duplicated utilities into zero-dep `infra/shared/` (`commands.mjs`, `github.mjs`, `status.mjs`, `logger.mjs`), staged into both Dockerfiles, Terraform's `archive_file.webhook_zip`, and `infra/hooks/cloud-deploy-reminder`.
- [x] Added Biome linting/formatting (`biome.json`), TypeScript `checkJs` (`tsconfig.json`), pre-commit hooks, `AbortSignal.timeout` + 429/5xx retries, hardened `CDPClient` in `rasterize_png.mjs`, and fail-fast webhook env validation.
