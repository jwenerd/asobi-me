output "webhook_url" {
  description = "HTTPS endpoint to configure in the Private GitHub App webhook settings."
  value       = google_cloudfunctions2_function.webhook.url
}

output "preview_bucket_name" {
  description = "Public GCS bucket hosting PR HTML previews, PNG stills, and MP4 renders."
  value       = google_storage_bucket.previews.name
}

output "preview_bucket_base_url" {
  description = "Base HTTPS URL for PR previews."
  value       = "https://storage.googleapis.com/${google_storage_bucket.previews.name}"
}

output "sessions_bucket_name" {
  description = "Private GCS bucket storing persisted Gemini CLI sessions (30-day TTL)."
  value       = google_storage_bucket.sessions.name
}

output "artifact_registry_repo" {
  description = "Artifact Registry Docker repository base path."
  value       = local.ar_base
}

output "concept_service_url" {
  value = google_cloud_run_v2_service.concept.uri
}

output "build_service_url" {
  value = google_cloud_run_v2_service.build.uri
}

output "tasks_queue_name" {
  value = google_cloud_tasks_queue.agent_tasks.name
}

output "media_bucket_name" {
  description = "Permanent public GCS bucket storing pre-rendered 2x looping MP4s and manifest.json."
  value       = google_storage_bucket.media.name
}

output "media_bucket_base_url" {
  description = "Base HTTPS URL for permanent pre-rendered MP4s."
  value       = "https://storage.googleapis.com/${google_storage_bucket.media.name}"
}

output "media_manifest_url" {
  description = "Public HTTPS URL of the MP4 render manifest consumed by the GitHub Pages gallery."
  value       = "https://storage.googleapis.com/${google_storage_bucket.media.name}/manifest.json"
}

output "render_job_name" {
  value = google_cloud_run_v2_job.render.name
}
