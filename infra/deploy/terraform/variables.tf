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
  description = "Default Gemini model ID for the Concept Cloud Run Service."
  type        = string
  default     = "gemini-4-helium"
}

variable "build_model" {
  description = "Default Gemini model ID for the Build Cloud Run Service."
  type        = string
  default     = "gemini-4-helium"
}

variable "neon_model" {
  description = "Higher-tier Gemini model ID selected via /neon comments."
  type        = string
  default     = "gemini-4-neon"
}

variable "fast_model" {
  description = "Fast Gemini model ID selected via /fast comments."
  type        = string
  default     = "gemini-4-hydrogen"
}

variable "concept_image" {
  description = "Optional override container image URL for asobi-concept-worker."
  type        = string
  default     = ""
}

variable "build_image" {
  description = "Optional override container image URL for asobi-build-worker."
  type        = string
  default     = ""
}
