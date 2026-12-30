output "id" {
  description = "Resource ID of the identity. Available once any registry role is assigned."
  value       = azurerm_user_assigned_identity.this.id

  # The app must not try to pull its image before the role exists.
  depends_on = [azurerm_role_assignment.acr_pull]
}

output "client_id" {
  description = "Client ID of the identity."
  value       = azurerm_user_assigned_identity.this.client_id
}
