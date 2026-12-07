# Cloud Agent Worker & Webhook Hygiene

- **Status**: Proposed
- **Scope**: Cloud Infra (`infra/worker/`, `infra/webhook/`, `infra/deploy/terraform/`)
- **Unlocks**: Faster GCS session/preview transfers, safe handling of long (>100 comment) GitHub threads, better cross-mode Gemini prompt cache hits, and zero copy-paste drift between webhook and worker

## Goal & Motivation

Follow-up cleanup items identified during the `infra/` senior code review after splitting `infra/worker/run-agent` into `src/git.mjs`, `src/gemini.mjs`, and `src/lanes/`:

1. **Lazy Comment Fetching & Direct `getComment(commentId)` (`infra/worker/src/github.mjs`, `run-agent`)**:
   - `listIssueComments` currently fetches only `?per_page=100` without pagination; on long Issues/PRs (>100 comments), `comments.find((c) => c.id === commentId)` silently misses the trigger comment (`triggerSource` becomes `""`).
   - On resumed `--resume latest` turns, the worker doesn't even need the historical comment list unless `--resume` fails and falls back to a fresh session.
2. **Shared GCS `Storage` Singleton & Parallel Transfers (`infra/worker/src/gcs.mjs`, `sessions.mjs`)**:
   - `uploadFile`, `uploadDirectory`, `downloadDirectory`, `downloadSession`, and `uploadSession` each default to `new Storage()`, re-initializing the SDK client per call instead of sharing a module-level singleton.
   - `uploadDirectory` and `downloadDirectory` transfer files sequentially in a `for` loop instead of with bounded concurrency.
3. **Cross-Mode Implicit Prompt Cache Sharing (`infra/worker/src/prompts.mjs`)**:
   - `Skills: ...` currently appears on line 2 *before* `headlessOverrides`, `uxContract`, and inlined `AGENTS.md`. Because `Skills:` varies by mode (`concept`, `build_sketch`, `bank`), different modes cannot share the `AGENTS.md` implicit prefix cache.
4. **Unify Duplicated Webhook / Worker Utilities (`infra/shared/`)**:
   - `parseSlashCommands` is duplicated in `infra/webhook/src/router.mjs` and `infra/worker/src/commands.mjs`.
   - GitHub App JWT + `ghFetch` + API helpers are duplicated (~90% identical) in `infra/webhook/src/github.mjs` and `infra/worker/src/github.mjs` (already drifted on `removeLabel` 404 handling and `addLabel` vs `addLabels`).
   - Initial status comment Markdown is hand-built in `infra/webhook/index.mjs` while `StatusTracker` owns updates in `infra/worker/src/status.mjs`.
5. **Automated JS Test Gate**:
   - Add `"test"` scripts to `infra/webhook/package.json` and `infra/worker/package.json` (and optionally a pre-commit / CI step) so `node --test` runs automatically alongside Ruby's `rake test` and RuboCop.

---

## Proposed Implementation Order

1. **Step A — Worker I/O & Correctness (zero Terraform changes):**
   - Add `getComment({ repoSlug, commentId, token })` in `infra/worker/src/github.mjs`; fetch only the triggering comment up front and lazy-load `listIssueComments` only on fresh/fallback turns (with `Link` pagination).
   - Share a module-level `defaultStorage` singleton in `infra/worker/src/gcs.mjs` and parallelize `uploadDirectory` / `downloadDirectory` with bounded concurrency (e.g., 6–8 in flight).
   - Move `Skills: ...` below inlined `AGENTS.md` in `infra/worker/src/prompts.mjs`.
2. **Step B — Shared `infra/shared/` Package:**
   - Extract `github.mjs`, `commands.mjs`, and status header formatting into `infra/shared/`.
   - Update `Dockerfile.concept`, `Dockerfile.build`, and Terraform's `webhook_zip` staging so both deploy targets bundle `infra/shared/` cleanly.
3. **Step C — JS Test Gate:**
   - Wire `node --test infra/webhook/test/*.test.mjs` and `node --test infra/worker/test/*.test.mjs` into `package.json` scripts and CI.
