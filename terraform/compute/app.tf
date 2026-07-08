resource "azurerm_service_plan" "main" {
  name                = "asp-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = "B2"
  tags                = var.tags
}

resource "azurerm_linux_web_app" "booking_api" {
  name                = "app-booking-${var.prefix}-${var.suffix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = azurerm_service_plan.main.id
  https_only          = true
  identity {
    type         = "UserAssigned"
    identity_ids = [var.booking_api_identity_id]
  }
  site_config {
    always_on = true
    application_stack {
      dotnet_version = "8.0"
    }
    health_check_path = "/health"
  }
  virtual_network_subnet_id = var.subnet_apps_id
  app_settings = {
    "ConnectionStrings__DefaultConnection"  = "@Microsoft.KeyVault(SecretUri=${var.kv_uri}secrets/sql-connection-string/)"
    "ConnectionStrings__Redis"              = "@Microsoft.KeyVault(SecretUri=${var.kv_uri}secrets/redis-connection-string/)"
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = var.application_insights_connection_string
    "AZURE_CLIENT_ID"                       = var.booking_api_identity_client_id
    "ASPNETCORE_ENVIRONMENT"                = "Production"
    "WEBSITE_RUN_FROM_PACKAGE"              = "1"
  }
  logs {
    application_logs {
      file_system_level = "Information"
    }
    http_logs {}
  }
  tags = var.tags
}


resource "azurerm_linux_web_app" "search_api" {
  name                = "app-search-${var.prefix}-${var.suffix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = azurerm_service_plan.main.id
  https_only          = true
  identity {
    type         = "UserAssigned"
    identity_ids = [var.search_api_identity_id]
  }
  site_config {
    always_on         = true
    health_check_path = "/health"
    application_stack {
      dotnet_version = "8.0"
    }
  }
  virtual_network_subnet_id = var.subnet_apps_id
  app_settings = {
    "ConnectionStrings__Redis"              = "@Microsoft.KeyVault(SecretUri=${var.kv_uri}secrets/redis-connection-string/)"
    "AZURE_CLIENT_ID"                       = var.search_api_identity_client_id
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = var.application_insights_connection_string
    "ASPNETCORE_ENVIRONMENT"                = "Production"
    "WEBSITE_RUN_FROM_PACKAGE"              = "1"
  }
  tags = var.tags
}

resource "azurerm_application_insights" "main" {
  name                = "appi-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name

  application_type = "web"

  tags = var.tags
}