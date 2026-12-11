provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  services = [
    "artifactregistry.googleapis.com",
    "cloudbuild.googleapis.com",
    "cloudfunctions.googleapis.com",
    "cloudtasks.googleapis.com",
    "eventarc.googleapis.com",
    "iam.googleapis.com",
    "run.googleapis.com",
    "secretmanager.googleapis.com",
    "storage.googleapis.com"
  ]

  ar_base = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.asobi_agent.repository_id}"

  resolved_concept_image = var.concept_image != "" ? var.concept_image : "${local.ar_base}/concept:latest"
  resolved_build_image   = var.build_image != "" ? var.build_image : "${local.ar_base}/build:latest"
}

resource "google_project_service" "enabled" {
  for_each           = toset(local.services)
  service            = each.value
  disable_on_destroy = false
}
