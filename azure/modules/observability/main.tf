data "azurerm_client_config" "actual" {}

resource "azurerm_network_watcher" "principal" {
  name                = "nw-parcial-redes"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_storage_account" "registros" {
  name = "stprlogs${substr(md5(data.azurerm_client_config.actual.subscription_id), 0, 12)}"

  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_network_watcher_flow_log" "principal" {
  name                 = "flow-log-parcial"
  network_watcher_name = azurerm_network_watcher.principal.name
  resource_group_name  = var.resource_group_name

  target_resource_id = var.vnet_id
  storage_account_id = azurerm_storage_account.registros.id

  enabled = true
  version = 2

  retention_policy {
    enabled = false
    days    = 0
  }

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_log_analytics_workspace" "principal" {
  name                = "law-parcial-redes"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  daily_quota_gb      = 0.1

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}
