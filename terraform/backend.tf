terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "tfstate105"
    container_name       = "tfstate"
    key                  = "travel-platform/terraform.tfstate"
    use_azuread_auth     = true

  }
}