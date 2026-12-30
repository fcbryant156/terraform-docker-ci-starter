locals {
  name = "${var.project_name}-${var.environment}"

  tags = merge(var.tags, {
    project     = var.project_name
    environment = var.environment
    managed_by  = "terraform"
  })
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name}"
  location = var.location
  tags     = local.tags
}

module "identity" {
  source = "./modules/identity"

  name                  = "id-${local.name}"
  resource_group_name   = azurerm_resource_group.this.name
  location              = azurerm_resource_group.this.location
  container_registry_id = try(var.container_registry.id, null)
  tags                  = local.tags
}

module "container_app" {
  source = "./modules/container_app"

  name                = local.name
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  image               = var.container_image
  identity_id         = module.identity.id
  registry_server     = try(var.container_registry.login_server, null)
  external_ingress    = var.external_ingress
  min_replicas        = var.min_replicas
  max_replicas        = var.max_replicas
  log_retention_days  = var.log_retention_days
  tags                = local.tags

  environment_variables = {
    APP_NAME        = var.project_name
    APP_ENVIRONMENT = var.environment
  }
}

module "github_oidc" {
  source = "./modules/github_oidc"
  count  = var.github_oidc_subject == null ? 0 : 1

  name                = "id-${local.name}-deploy"
  resource_group_name = azurerm_resource_group.this.name
  resource_group_id   = azurerm_resource_group.this.id
  location            = azurerm_resource_group.this.location
  subject             = var.github_oidc_subject
  tags                = local.tags
}
