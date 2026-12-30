variable "project_name" {
  description = "Short project name, used in resource names and tags."
  type        = string
  default     = "status-service"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]*(-[a-z0-9]+)*$", var.project_name)) && length(var.project_name) <= 20
    error_message = "Use at most 20 lowercase letters, digits and single hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Must be dev, staging or prod."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "eastus2"
}

variable "tags" {
  description = "Extra tags. The standard project, environment and managed_by tags take precedence."
  type        = map(string)
  default     = {}
}

variable "container_image" {
  description = "Full image reference, for example myregistry.azurecr.io/status-service:1.0.0."
  type        = string

  validation {
    condition     = can(regex("(:[A-Za-z0-9_][A-Za-z0-9_.-]*|@sha256:[a-f0-9]{64})$", var.container_image)) && !endswith(var.container_image, ":latest")
    error_message = "Pin the image to a digest or to a tag other than latest."
  }
}

variable "container_registry" {
  description = "Existing Azure Container Registry to pull from with managed identity. Leave null for a public image."
  type = object({
    id           = string
    login_server = string
  })
  default = null
}

variable "external_ingress" {
  description = "Whether the app is reachable from the internet."
  type        = bool
  default     = true
}

variable "min_replicas" {
  description = "Minimum replicas. 0 scales to zero when idle, at the cost of a cold start."
  type        = number
  default     = 0
}

variable "max_replicas" {
  description = "Maximum replicas."
  type        = number
  default     = 3

  validation {
    condition     = var.max_replicas >= 1 && var.max_replicas >= var.min_replicas
    error_message = "Must be at least 1 and no lower than min_replicas."
  }
}

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
  default     = 30

  validation {
    condition     = var.log_retention_days >= 30 && var.log_retention_days <= 730
    error_message = "Must be between 30 and 730."
  }
}

variable "github_oidc_subject" {
  description = "Exact subject claim of the GitHub Actions token allowed to deploy. Leave null to skip the deployment identity."
  type        = string
  default     = null

  validation {
    condition     = var.github_oidc_subject == null || can(regex("^repo:[^*]+$", var.github_oidc_subject))
    error_message = "Must start with repo: and contain no wildcards."
  }
}
