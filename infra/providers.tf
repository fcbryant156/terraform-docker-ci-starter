terraform {
  required_version = ">= 1.11"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }

  # Partial configuration: supply the rest with -backend-config=backend.hcl.
  backend "azurerm" {}
}

# Credentials never appear here. Use `az login` locally, or OIDC in CI by setting
# ARM_USE_OIDC, ARM_CLIENT_ID, ARM_TENANT_ID and ARM_SUBSCRIPTION_ID.
provider "azurerm" {
  # Registration needs subscription-wide rights; see the README for the one-time commands.
  resource_provider_registrations = "none"

  features {}
}
