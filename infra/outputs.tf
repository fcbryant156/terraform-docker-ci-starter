output "resource_group_name" {
  description = "Resource group that holds the service."
  value       = azurerm_resource_group.this.name
}

output "app_url" {
  description = "HTTPS URL of the container app."
  value       = module.container_app.url
}

output "app_identity_client_id" {
  description = "Client ID of the identity the app runs as."
  value       = module.identity.client_id
}

output "github_deploy_client_id" {
  description = "Value for ARM_CLIENT_ID in GitHub Actions, or null when github_oidc_subject is unset."
  value       = one(module.github_oidc[*].client_id)
}
