resource "google_cloud_run_v2_job" "concept" {
  name                = "asobi-concept-job"
  location            = var.region
  deletion_protection = false

  template {
    template {
      max_retries     = 0
      timeout         = "240s"
      service_account = google_service_account.worker.email

      containers {
        image = local.resolved_concept_image

        resources {
          limits = {
            cpu    = "1"
            memory = "1Gi"
          }
        }

        env {
          name  = "GCP_PROJECT_ID"
          value = var.project_id
        }
        env {
          name  = "GCP_REGION"
          value = var.region
        }
        env {
          name  = "REPO_SLUG"
          value = var.repo_slug
        }
        env {
          name  = "SESSIONS_BUCKET"
          value = google_storage_bucket.sessions.name
        }
        env {
          name  = "CONCEPT_MODEL"
          value = var.concept_model
        }
        env {
          name  = "FAST_MODEL"
          value = var.fast_model
        }
        env {
          name = "GITHUB_APP_ID"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.secrets["github-app-id"].secret_id
              version = "latest"
            }
          }
        }
        env {
          name = "GITHUB_APP_PRIVATE_KEY"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.secrets["github-app-private-key"].secret_id
              version = "latest"
            }
          }
        }
        env {
          name = "GEMINI_API_KEY"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.secrets["gemini-api-key"].secret_id
              version = "latest"
            }
          }
        }
      }
    }
  }

  depends_on = [google_secret_manager_secret_iam_member.worker_secrets]
}

resource "google_cloud_run_v2_job" "build" {
  name                = "asobi-build-job"
  location            = var.region
  deletion_protection = false

  template {
    template {
      max_retries     = 0
      timeout         = "900s"
      service_account = google_service_account.worker.email

      containers {
        image = local.resolved_build_image

        resources {
          limits = {
            cpu    = "4"
            memory = "4Gi"
          }
        }

        env {
          name  = "GCP_PROJECT_ID"
          value = var.project_id
        }
        env {
          name  = "GCP_REGION"
          value = var.region
        }
        env {
          name  = "REPO_SLUG"
          value = var.repo_slug
        }
        env {
          name  = "PREVIEW_BUCKET"
          value = google_storage_bucket.previews.name
        }
        env {
          name  = "SESSIONS_BUCKET"
          value = google_storage_bucket.sessions.name
        }
        env {
          name  = "BUILD_MODEL"
          value = var.build_model
        }
        env {
          name  = "FAST_MODEL"
          value = var.fast_model
        }
        env {
          name  = "CHROME_BIN"
          value = "/usr/bin/chromium"
        }
        env {
          name  = "CHROME_NO_SANDBOX"
          value = "1"
        }
        env {
          name = "GITHUB_APP_ID"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.secrets["github-app-id"].secret_id
              version = "latest"
            }
          }
        }
        env {
          name = "GITHUB_APP_PRIVATE_KEY"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.secrets["github-app-private-key"].secret_id
              version = "latest"
            }
          }
        }
        env {
          name = "GEMINI_API_KEY"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.secrets["gemini-api-key"].secret_id
              version = "latest"
            }
          }
        }
      }
    }
  }

  depends_on = [google_secret_manager_secret_iam_member.worker_secrets]
}

resource "google_cloud_run_v2_job" "render" {
  name                = "asobi-render-job"
  location            = var.region
  deletion_protection = false

  template {
    template {
      max_retries     = 0
      timeout         = "1800s"
      service_account = google_service_account.worker.email

      containers {
        image   = local.resolved_build_image
        command = ["node", "/app/worker/render-loops"]

        resources {
          limits = {
            cpu    = "4"
            memory = "4Gi"
          }
        }

        env {
          name  = "GCP_PROJECT_ID"
          value = var.project_id
        }
        env {
          name  = "GCP_REGION"
          value = var.region
        }
        env {
          name  = "REPO_SLUG"
          value = var.repo_slug
        }
        env {
          name  = "MEDIA_BUCKET"
          value = google_storage_bucket.media.name
        }
        env {
          name  = "CHROME_BIN"
          value = "/usr/bin/chromium"
        }
        env {
          name  = "CHROME_NO_SANDBOX"
          value = "1"
        }
        env {
          name  = "CONCURRENCY"
          value = "2"
        }
        env {
          name = "GITHUB_APP_ID"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.secrets["github-app-id"].secret_id
              version = "latest"
            }
          }
        }
        env {
          name = "GITHUB_APP_PRIVATE_KEY"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.secrets["github-app-private-key"].secret_id
              version = "latest"
            }
          }
        }
      }
    }
  }

  depends_on = [google_secret_manager_secret_iam_member.worker_secrets]
}

locals {
  webhook_src_files = fileset("${path.module}/../../webhook", "src/**/*.mjs")
  shared_files      = fileset("${path.module}/../../shared", "*.mjs")
}

data "archive_file" "webhook_zip" {
  type        = "zip"
  output_path = "${path.module}/.terraform/webhook-source.zip"

  source {
    filename = "package.json"
    content = replace(
      file("${path.module}/../../webhook/package.json"),
      "\"main\": \"index.mjs\"",
      "\"main\": \"webhook/index.mjs\""
    )
  }

  source {
    filename = "package-lock.json"
    content  = file("${path.module}/../../webhook/package-lock.json")
  }

  source {
    filename = "webhook/index.mjs"
    content  = file("${path.module}/../../webhook/index.mjs")
  }

  dynamic "source" {
    for_each = local.webhook_src_files
    content {
      filename = "webhook/${source.value}"
      content  = file("${path.module}/../../webhook/${source.value}")
    }
  }

  dynamic "source" {
    for_each = local.shared_files
    content {
      filename = "shared/${source.value}"
      content  = file("${path.module}/../../shared/${source.value}")
    }
  }
}

resource "google_storage_bucket_object" "webhook_zip" {
  name   = "webhook-${data.archive_file.webhook_zip.output_md5}.zip"
  bucket = google_storage_bucket.fn_source.name
  source = data.archive_file.webhook_zip.output_path
}

resource "google_cloudfunctions2_function" "webhook" {
  name     = "asobi-webhook"
  location = var.region

  build_config {
    runtime     = "nodejs22"
    entry_point = "githubWebhook"

    source {
      storage_source {
        bucket = google_storage_bucket.fn_source.name
        object = google_storage_bucket_object.webhook_zip.name
      }
    }
  }

  service_config {
    max_instance_count    = 3
    available_memory      = "256M"
    timeout_seconds       = 60
    ingress_settings      = "ALLOW_ALL"
    service_account_email = google_service_account.webhook.email

    environment_variables = {
      GCP_PROJECT_ID       = var.project_id
      GCP_REGION           = var.region
      REPO_SLUG            = var.repo_slug
      ALLOWED_GITHUB_LOGIN = var.allowed_github_login
      PREVIEW_BUCKET       = google_storage_bucket.previews.name
      CONCEPT_JOB_NAME     = google_cloud_run_v2_job.concept.name
      BUILD_JOB_NAME       = google_cloud_run_v2_job.build.name
      RENDER_JOB_NAME      = google_cloud_run_v2_job.render.name
    }

    secret_environment_variables {
      key        = "GITHUB_APP_ID"
      project_id = var.project_id
      secret     = google_secret_manager_secret.secrets["github-app-id"].secret_id
      version    = "latest"
    }
    secret_environment_variables {
      key        = "GITHUB_APP_PRIVATE_KEY"
      project_id = var.project_id
      secret     = google_secret_manager_secret.secrets["github-app-private-key"].secret_id
      version    = "latest"
    }
    secret_environment_variables {
      key        = "GITHUB_WEBHOOK_SECRET"
      project_id = var.project_id
      secret     = google_secret_manager_secret.secrets["github-webhook-secret"].secret_id
      version    = "latest"
    }
  }

  depends_on = [
    google_project_service.enabled,
    google_secret_manager_secret_iam_member.webhook_secrets
  ]
}

resource "google_cloud_run_service_iam_member" "webhook_public_invoker" {
  project  = var.project_id
  location = var.region
  service  = google_cloudfunctions2_function.webhook.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}
