resource "azurerm_private_dns_zone" "postgresql" {
  name                = "parcial.postgres.database.azure.com"
  resource_group_name = var.resource_group_name

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "postgresql" {
  name                  = "link-postgresql-vnet"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.postgresql.name
  virtual_network_id    = var.vnet_id
  registration_enabled  = false
}

resource "azurerm_postgresql_flexible_server" "principal" {
  name                = var.server_name
  resource_group_name = var.resource_group_name
  location            = var.location

  version = "16"

  delegated_subnet_id           = var.database_subnet_id
  private_dns_zone_id           = azurerm_private_dns_zone.postgresql.id
  public_network_access_enabled = false

  administrator_login    = "parcialadmin"
  administrator_password = var.database_password

  sku_name   = "B_Standard_B1ms"
  storage_mb = 32768

  backup_retention_days        = 7
  geo_redundant_backup_enabled = false
  auto_grow_enabled            = false

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.postgresql
  ]

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_postgresql_flexible_server_database" "telemetria" {
  name      = "telemetria"
  server_id = azurerm_postgresql_flexible_server.principal.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}
