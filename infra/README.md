# Asobi Cloud Creative Agent (`infra/`)

GitHub-native creative coding agent for `jwenerd/asobi-me` powered by:
- **Cloud Run Function (`infra/webhook/`)** — verifies `X-Hub-Signature-256`, enforces `jwenerd` allowlist, reacts with 👀, applies `agent:running`, enqueues Cloud Tasks to private Cloud Run Services (`asobi-concept-worker`, `asobi-build-worker`), dispatches `asobi-render-job` on `push` to `main`, and cleans up GCS PR previews when PRs close.
- **Cloud Run Services + Render Job (`infra/worker/` + `infra/docker/`)** — private `min_instance_count = 0`, `concurrency = 1` Cloud Run Services (`serve-agent`) run headless Gemini CLI (`@google/gemini-cli`) against `.agents/skills/` with ~2–5s cold starts (<1s warm reuse) to brainstorm concepts on Issues, `/bank` concepts into `ideas/`, and `/build` (auto-detecting sketch vs sequence, or explicit `/build sketch` / `/build sequence`) into Draft PRs with focused GCS HTML previews + PNG thumbnails; `render-loops` (`asobi-render-job`) runs as a Cloud Run Job to pre-render 2× looping MP4s into a permanent public GCS media bucket (`manifest.json`).
- **Shared Utilities (`infra/shared/`)** — zero-dependency Node 22 ESM modules (`commands.mjs`, `github.mjs`, `status.mjs`, `logger.mjs`) shared by both `infra/webhook/` and `infra/worker/` and staged automatically into both Docker images and the Terraform Cloud Function zip.
- **Terraform (`infra/deploy/terraform/`)** — provisions Artifact Registry, public 30-day-TTL GCS previews bucket, permanent public GCS media bucket, Secret Manager shells, IAM service accounts, Cloud Tasks queue (`asobi-agent-tasks`), Cloud Run Function, private Cloud Run Services, and the MP4 render Cloud Run Job.

---

## Local Testing (Stage A)

```sh
# Ruby + JS lint, typecheck & tests
source /opt/homebrew/opt/chruby/share/chruby/chruby.sh && chruby 3.4.1
bundle exec rake lint:all
bundle exec rake test
bundle exec rake test:infra
bundle exec bin/build-site --only 01-solar-greenhouse --out /tmp/test-only-site

# JS lint, format, typecheck & unit tests directly
npm run check:js            # biome check + tsc --noEmit + node --test (shared/webhook/worker)
npm run format:js           # auto-format & organize imports via Biome

# Local dry-run of worker prompt & model resolution
node infra/worker/run-agent --local-fixture infra/worker/test/fixtures/concept_issue.json --dry-run

# Terraform format & validation
terraform -chdir=infra/deploy/terraform fmt -check
terraform -chdir=infra/deploy/terraform init -backend=false
terraform -chdir=infra/deploy/terraform validate
```

---

## GCP Bootstrap & Deployment (Stages B & C)

### 1. Create Project, Link Billing, and Bootstrap Terraform State Bucket
```sh
export PROJECT_ID="asobi-me-agent"
export REGION="us-central1"

gcloud projects create "$PROJECT_ID" --name="Asobi Creative Agent"
gcloud config set project "$PROJECT_ID"
# Link your billing account (find ID via `gcloud billing accounts list`)
gcloud billing projects link "$PROJECT_ID" --billing-account="<BILLING_ACCOUNT_ID>"

gcloud services enable storage.googleapis.com
gcloud storage buckets create "gs://${PROJECT_ID}-tfstate" --location="$REGION" --uniform-bucket-level-access
gcloud storage buckets update "gs://${PROJECT_ID}-tfstate" --versioning
```

### 2. Provision Registry & Secrets First (Before Building Images)
```sh
cp infra/deploy/terraform/terraform.tfvars.example infra/deploy/terraform/terraform.tfvars
terraform -chdir=infra/deploy/terraform init -backend-config="bucket=${PROJECT_ID}-tfstate" -backend-config="prefix=asobi-agent"

# Provision APIs, Artifact Registry, Secret Manager shells, and buckets first
terraform -chdir=infra/deploy/terraform apply \
  -target=google_project_service.enabled \
  -target=google_artifact_registry_repository.asobi_agent \
  -target=google_storage_bucket.previews \
  -target=google_storage_bucket.fn_source \
  -target=google_secret_manager_secret.secrets
```

### 3. Build & Push Container Images via Cloud Build (No Local Docker Needed)
```sh
export AR_BASE="${REGION}-docker.pkg.dev/${PROJECT_ID}/asobi-agent"

# Concept image (Stage B)
gcloud builds submit --config infra/docker/cloudbuild.concept.yaml \
  --substitutions="_IMAGE=${AR_BASE}/concept:latest" .

# Build image (Stage C)
gcloud builds submit --config infra/docker/cloudbuild.build.yaml \
  --substitutions="_IMAGE=${AR_BASE}/build:latest" .
```

### 4. Register Private GitHub App & Populate Secrets
Create a **Private** GitHub App (`asobi-agent`) in GitHub Settings → Developer settings → GitHub Apps:
- **Repository permissions:**
  - `Contents`: Read & write
  - `Issues`: Read & write
  - `Pull requests`: Read & write
  - `Metadata`: Read-only
- **Subscribe to events:** `Issues`, `Issue comment`, `Pull request`, `Push`
- Generate a Webhook Secret (`openssl rand -hex 32`), generate & download the `.pem` Private Key, and install the App **only** on `jwenerd/asobi-me`.

Populate Secret Manager:
```sh
printf '%s' "<GITHUB_APP_ID>" | gcloud secrets versions add github-app-id --data-file=-
gcloud secrets versions add github-app-private-key --data-file="/path/to/asobi-agent.private-key.pem"
printf '%s' "<GITHUB_WEBHOOK_SECRET>" | gcloud secrets versions add github-webhook-secret --data-file=-
printf '%s' "<GEMINI_API_KEY>" | gcloud secrets versions add gemini-api-key --data-file=-
```

### 5. Apply Full Terraform Stack & Set GitHub Webhook URL
```sh
terraform -chdir=infra/deploy/terraform apply
terraform -chdir=infra/deploy/terraform output -raw webhook_url
```
Paste the printed `webhook_url` into the GitHub App's **Webhook URL** field and set **Content type** to `application/json`.

---

## Pre-Rendered 2× Looping MP4s (`asobi-render-job`)
- **Trigger:** Pushes to `main` touching `sketches/` or `sequences/` (excluding `SPEC.md` and `.DS_Store`) dispatch `asobi-render-job` via `asobi-webhook`, and per-piece cache digests hash only the piece's own directory. Changes to `lib/studio/`, `assets/`, or `Gemfile.lock` never trigger automatic cloud re-renders; use `FORCE_RENDER=1` (or bump `Studio::LoopRenderer::CACHE_VERSION`) for an intentional global rebuild.
- **Cache & Storage:** Renders 1 loop in Headless Chrome (`chrome_rasterizer.mjs`), muxes 2× (`repeat: 2`) into H.264 `yuv420p` (`CRF 18`, `+faststart`) via `ffmpeg`, uploads content-addressed MP4s to `gs://<project_id>-media/mp4/<kind>/<slug>/<digest>.mp4`, and updates `manifest.json` incrementally.
- **Manual backfill / targeted render:**
  ```sh
  gcloud run jobs execute asobi-render-job --region=us-central1
  # Optional targeted / forced re-render:
  gcloud run jobs execute asobi-render-job --region=us-central1 \
    --update-env-vars="TARGET_SLUGS=17-snowman-wave,FORCE_RENDER=1"
  ```

---

## Troubleshooting
- **Image pulls fail during initial `terraform apply`:** Run step 2 (`-target=...`) and step 3 (`gcloud builds submit`) before the full `terraform apply` so `concept:latest` and `build:latest` already exist in Artifact Registry.
- **Label `agent:running` stuck after manual cancel:** Remove the `agent:running` label from the Issue/PR in GitHub; normal job failures and timeouts clear it automatically via `finally`.
- **Cloud Run execution logs:** Failed turns post a direct Cloud Run Job log link in the Issue/PR comment.
