resource "google_service_account" "webhook" {
  account_id   = "asobi-webhook-sa"
  display_name = "Asobi Webhook Cloud Run Function SA"
  depends_on   = [google_project_service.enabled]
}

resource "google_service_account" "worker" {
  account_id   = "asobi-worker-sa"
  display_name = "Asobi Worker Cloud Run Jobs SA"
  depends_on   = [google_project_service.enabled]
}

locals {
  webhook_secrets = ["github-app-id", "github-app-private-key", "github-webhook-secret"]
  worker_secrets  = ["github-app-id", "github-app-private-key", "gemini-api-key"]
}

resource "google_secret_manager_secret_iam_member" "webhook_secrets" {
  for_each  = toset(local.webhook_secrets)
  secret_id = google_secret_manager_secret.secrets[each.value].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.webhook.email}"
}

resource "google_secret_manager_secret_iam_member" "worker_secrets" {
  for_each  = toset(local.worker_secrets)
  secret_id = google_secret_manager_secret.secrets[each.value].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_storage_bucket_iam_member" "webhook_preview_cleanup" {
  bucket = google_storage_bucket.previews.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.webhook.email}"
}

resource "google_storage_bucket_iam_member" "worker_preview_upload" {
  bucket = google_storage_bucket.previews.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_storage_bucket_iam_member" "worker_sessions_access" {
  bucket = google_storage_bucket.sessions.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_storage_bucket_iam_member" "worker_media_admin" {
  bucket = google_storage_bucket.media.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_cloud_run_v2_service_iam_member" "webhook_invoke_concept" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.concept.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${google_service_account.webhook.email}"
}

resource "google_cloud_run_v2_service_iam_member" "webhook_invoke_build" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.build.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${google_service_account.webhook.email}"
}

resource "google_cloud_tasks_queue_iam_member" "webhook_enqueuer" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_tasks_queue.agent_tasks.name
  role     = "roles/cloudtasks.enqueuer"
  member   = "serviceAccount:${google_service_account.webhook.email}"
}

resource "google_service_account_iam_member" "webhook_act_as_self" {
  service_account_id = google_service_account.webhook.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.webhook.email}"
}

resource "google_cloud_run_v2_job_iam_member" "webhook_invoke_render" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_job.render.name
  role     = "roles/run.developer"
  member   = "serviceAccount:${google_service_account.webhook.email}"
}
