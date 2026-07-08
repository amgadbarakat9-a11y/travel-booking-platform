resource "azurerm_public_ip" "agw" {
  name                = "pip-agw-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_application_gateway" "main" {
  name                = "agw-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
  sku {
    name     = "WAF_v2"
    tier     = "WAF_v2"
    capacity = 1
  }

  #wafConfiguration
  waf_configuration {
    enabled          = true
    firewall_mode    = "Prevention"
    rule_set_type    = "OWASP"
    rule_set_version = "3.2"
  }

  gateway_ip_configuration {
    name      = "agw-ip-config"
    subnet_id = var.subnet_agw_id
  }

  # Frontend IP
  frontend_ip_configuration {
    name                 = "agw-frontend-ip"
    public_ip_address_id = azurerm_public_ip.agw.id
  }
  # Frontend Port — HTTPS
  frontend_port {
    name = "port-443"
    port = 443
  }
  # Frontend Port — HTTP 
  frontend_port {
    name = "port-80"
    port = 80
  }

  # Backend Pool 1: Booking API
  backend_address_pool {
    name  = "pool-booking-api"
    fqdns = [var.booking_api_fqdn]
  }
  # Backend Pool 2: Search API
  backend_address_pool {
    name  = "pool-search-api"
    fqdns = [var.search_api_fqdn]
  }
  # Backend Pool 3: Frontend VM
  backend_address_pool {
    name         = "pool-frontend"
    ip_addresses = [var.frontend_vm_private_ip]
  }

  backend_http_settings {
    name                                = "settings-api"
    cookie_based_affinity               = "Disabled"
    port                                = 443
    protocol                            = "Https"
    request_timeout                     = 30
    pick_host_name_from_backend_address = true
  }

  backend_http_settings {
    name                  = "settings-frontend"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 20
  }

  # HEALTH PROBES
  probe {
    name                = "probe-booking-api"
    protocol            = "Https"
    path                = "/health"
    host                = var.booking_api_fqdn
    interval            = 30
    timeout             = 10
    unhealthy_threshold = 3
    match {
      status_code = ["200"]
    }
  }
  probe {
    name                = "probe-search-api"
    protocol            = "Https"
    path                = "/health"
    host                = var.search_api_fqdn
    interval            = 30
    timeout             = 10
    unhealthy_threshold = 3
    match { status_code = ["200"] }
  }
  probe {
    name                = "probe-frontend"
    protocol            = "Http"
    path                = "/"
    host                = var.frontend_vm_private_ip
    interval            = 30
    timeout             = 10
    unhealthy_threshold = 3
    match { status_code = ["200"] }
  }

  # LISTENERS
  http_listener {
    name                           = "listener-https"
    frontend_ip_configuration_name = "agw-frontend-ip"
    frontend_port_name             = "port-443"
    protocol                       = "Https"
    ssl_certificate_name           = "ssl-cert"
  }
  http_listener {
    name                           = "listener-http"
    frontend_ip_configuration_name = "agw-frontend-ip"
    frontend_port_name             = "port-80"
    protocol                       = "Http"
  }

  # ROUTING RULES
  redirect_configuration {
    name                 = "redirect-http-to-https"
    redirect_type        = "Permanent"
    target_listener_name = "listener-https"
    include_path         = true
    include_query_string = true
  }
  request_routing_rule {
    name                        = "rule-http-redirect"
    rule_type                   = "Basic"
    priority                    = 100
    http_listener_name          = "listener-http"
    redirect_configuration_name = "redirect-http-to-https"
  }

  url_path_map {
    name                               = "url-path-map"
    default_backend_address_pool_name  = "pool-frontend"
    default_backend_http_settings_name = "settings-frontend"
    path_rule {
      name                       = "rule-booking-api"
      paths                      = ["/api/booking/*"]
      backend_address_pool_name  = "pool-booking-api"
      backend_http_settings_name = "settings-api"
    }
    path_rule {
      name                       = "rule-search-api"
      paths                      = ["/api/search/*"]
      backend_address_pool_name  = "pool-search-api"
      backend_http_settings_name = "settings-api"
    }
  }
  request_routing_rule {
    name               = "rule-https-routing"
    rule_type          = "PathBasedRouting"
    priority           = 200
    http_listener_name = "listener-https"
    url_path_map_name  = "url-path-map"
  }

  ssl_certificate {
    name     = "ssl-cert"
    data     = var.ssl_certificate_data
    password = var.ssl_certificate_password
  }
}