variable "name" {
  description = "Base name for the app and its supporting resources."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "tags" {
  description = "Tags for every resource."
  type        = map(string)
  default     = {}
}

variable "image" {
  description = "Full image reference."
  type        = string
}

variable "identity_id" {
  description = "User-assigned identity the app runs as."
  type        = string
}

variable "registry_server" {
  description = "Registry login server to pull from with the identity, or null for a public image."
  type        = string
  default     = null
}

variable "port" {
  description = "Port the container listens on."
  type        = number
  default     = 8000
}

variable "health_path" {
  description = "HTTP path used by the probes."
  type        = string
  default     = "/healthz"
}

variable "cpu" {
  description = "vCPU per replica."
  type        = number
  default     = 0.25
}

variable "memory" {
  description = "Memory per replica. Must be 2 GiB per vCPU."
  type        = string
  default     = "0.5Gi"
}

variable "external_ingress" {
  description = "Whether the app is reachable from the internet."
  type        = bool
  default     = false
}

variable "min_replicas" {
  description = "Minimum replicas."
  type        = number
  default     = 0
}

variable "max_replicas" {
  description = "Maximum replicas."
  type        = number
  default     = 3
}

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
  default     = 30
}

variable "environment_variables" {
  description = "Non-secret environment variables. Put secrets in Key Vault instead."
  type        = map(string)
  default     = {}
}
