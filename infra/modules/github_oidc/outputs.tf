output "client_id" {
  description = "Client ID of the deployment identity."
  value       = azurerm_user_assigned_identity.this.client_id
}
