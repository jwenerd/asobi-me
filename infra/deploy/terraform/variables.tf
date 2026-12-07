variable "project_id" {
  description = "GCP project ID hosting the asobi-me agent infrastructure."
  type        = string
}

variable "region" {
  description = "GCP region for Artifact Registry, GCS, Cloud Run Function, and Cloud Run Jobs."
  type        = string
  default     = "us-central1"
}

variable "repo_slug" {
  description = "Target GitHub repository in owner/repo format."
  type        = string
  default     = "jwenerd/asobi-me"
}

variable "allowed_github_login" {
  description = "Single GitHub username permitted to trigger the agent."
  type        = string
  default     = "jwenerd"
}

variable "concept_model" {
  description = "Default Gemini model ID for the Concept Cloud Run Job."
  type        = string
  default     = "gemini-4-neon"
}

variable "build_model" {
  description = "Default Gemini model ID for the Build Cloud Run Job."
  type        = string
  default     = "gemini-4-neon"
}

variable "fast_model" {
  description = "Fast Gemini model ID selected via /fast comments."
  type        = string
  default     = "gemini-4-hydrogen"
}

variable "concept_image" {
  description = "Optional override container image URL for asobi-concept-job."
  type        = string
  default     = ""
}

variable "build_image" {
  description = "Optional override container image URL for asobi-build-job."
  type        = string
  default     = ""
}
