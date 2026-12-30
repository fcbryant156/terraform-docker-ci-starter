variable "name" {
  description = "Name of the deployment identity."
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

variable "resource_group_id" {
  description = "Resource group the identity may manage."
  type        = string
}

variable "subject" {
  description = "Exact subject claim of the trusted GitHub Actions token."
  type        = string
}
