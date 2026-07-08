resource "azurerm_mssql_server" "main" {
  name                          = "sql-${var.prefix}-${var.suffix}"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  version                       = "12.0"
  administrator_login           = var.sql_admin_username
  administrator_login_password  = var.sql_admin_password
  minimum_tls_version           = "1.2"
  public_network_access_enabled = false
  azuread_administrator {
    login_username = "AzureAD Admin"
    object_id      = var.current_object_id
  }
  tags = var.tags
}

resource "azurerm_mssql_database" "main" {
  name                      = "db-${var.prefix}"
  server_id                 = azurerm_mssql_server.main.id
  sku_name                  = "S1"
  max_size_gb               = 2
  zone_redundant            = false
  tags                      = var.tags
}

resource "azurerm_private_endpoint" "sql" {
  name                = "pe-sql-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_data_id
  private_service_connection {
    name                           = "psc-sql-${var.prefix}"
    private_connection_resource_id = azurerm_mssql_server.main.id
    subresource_names              = ["sqlServer"]
    is_manual_connection           = false
  }
  private_dns_zone_group {
    name                 = "dns-sql-${var.prefix}"
    private_dns_zone_ids = [azurerm_private_dns_zone.sql.id]
  }
  tags = var.tags
}
resource "azurerm_private_dns_zone" "sql" {
  name                = "privatelink.database.windows.net"
  resource_group_name = var.resource_group_name
  tags                = var.tags
}
resource "azurerm_private_dns_zone_virtual_network_link" "sql" {
  name                  = "dns-link-sql-${var.prefix}"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.sql.name
  virtual_network_id    = var.vnet_id
  registration_enabled  = false
}

resource "azurerm_redis_cache" "main" {
  name                = "redis-${var.prefix}-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  capacity            = 1
  family              = "C"
  sku_name            = "Standard"
  enable_non_ssl_port = false
  minimum_tls_version = "1.2"
  redis_configuration {
    maxmemory_policy = "allkeys-lru"
  }
  public_network_access_enabled = false
}

resource "azurerm_private_endpoint" "redis" {
  name                = "pe-redis-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_data_id
  private_service_connection {
    name                           = "psc-redis-${var.prefix}"
    private_connection_resource_id = azurerm_redis_cache.main.id
    subresource_names              = ["redisCache"]
    is_manual_connection           = false
  }
  private_dns_zone_group {
    name                 = "dns-redis-${var.prefix}"
    private_dns_zone_ids = [azurerm_private_dns_zone.redis.id]
  }
  tags = var.tags
}

resource "azurerm_private_dns_zone" "redis" {
  name                = "privatelink.redis.cache.windows.net"
  resource_group_name = var.resource_group_name
  tags                = var.tags
}
resource "azurerm_private_dns_zone_virtual_network_link" "redis" {
  name                  = "dns-link-redis-${var.prefix}"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.redis.name
  virtual_network_id    = var.vnet_id
  registration_enabled  = false
}

