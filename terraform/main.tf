data "azurerm_client_config" "current" {}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

locals {
  prefix = "${var.project}-${var.environment}"

  suffix = random_string.suffix.result

  tags = {
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "Terraform"
    CreatedDate = "2026"
  }
}

resource "azurerm_resource_group" "main" {
  name     = "rg-${local.prefix}"
  location = var.location
  tags     = local.tags
}

module "Network" {
  source              = "./Network"
  prefix              = local.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags
}

module "Database" {
  source              = "./Database"
  prefix              = local.prefix
  suffix              = local.suffix
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  vnet_id             = module.Network.vnet_id
  subnet_data_id      = module.Network.subnet_data_id
  sql_admin_username  = var.sql_admin_username
  sql_admin_password  = var.sql_admin_password
  current_object_id   = data.azurerm_client_config.current.object_id
  tags                = local.tags
  depends_on          = [module.Network]
}

module "security" {
  source                  = "./security"
  prefix                  = local.prefix
  suffix                  = local.suffix
  location                = var.location
  resource_group_name     = azurerm_resource_group.main.name
  tenant_id               = data.azurerm_client_config.current.tenant_id
  current_object_id       = data.azurerm_client_config.current.object_id
  sql_connection_string   = module.Database.sql_connection_string
  redis_connection_string = module.Database.redis_connection_string
  tags                    = local.tags
  depends_on              = [module.Database]
}

module "compute" {
  source                         = "./compute"
  prefix                         = local.prefix
  suffix                         = local.suffix
  location                       = var.location
  resource_group_name            = azurerm_resource_group.main.name
  subnet_apps_id                 = module.Network.subnet_apps_id
  subnet_vm_id                   = module.Network.subnet_vm_id
  vm_admin_username              = var.vm_admin_username
  vm_admin_password              = var.vm_admin_password
  booking_api_identity_id        = module.security.booking_api_identity_id
  booking_api_identity_client_id = module.security.booking_api_identity_client_id
  search_api_identity_id         = module.security.search_api_identity_id
  search_api_identity_client_id  = module.security.search_api_identity_client_id
  kv_uri                         = module.security.key_vault_uri
  tags                           = local.tags
  depends_on                     = [module.security]
}

module "gateway" {
  source                   = "./appGatway"
  prefix                   = local.prefix
  location                 = var.location
  resource_group_name      = azurerm_resource_group.main.name
  subnet_agw_id            = module.Network.subnet_agw_id
  booking_api_fqdn         = module.compute.booking_api_fqdn
  search_api_fqdn          = module.compute.search_api_fqdn
  frontend_vm_private_ip   = module.compute.frontend_vm_private_ip
  ssl_certificate_data     = var.ssl_certificate_data
  ssl_certificate_password = var.ssl_certificate_password
  tags                     = local.tags
  depends_on               = [module.compute]
}