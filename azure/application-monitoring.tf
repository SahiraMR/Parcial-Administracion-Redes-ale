resource "azurerm_virtual_machine_extension" "monitor" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = module.compute.vm_id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true
}

resource "azurerm_monitor_data_collection_rule" "aplicacion" {
  name                = "dcr-parcial-telemetria"
  resource_group_name = module.network.resource_group_name
  location            = var.location
  kind                = "Linux"

  destinations {
    log_analytics {
      workspace_resource_id = module.observability.workspace_id
      name                  = "registros-azure"
    }
  }

  data_sources {
    syslog {
      name           = "registros-motor"
      facility_names = ["local0"]
      log_levels     = ["Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]
      streams        = ["Microsoft-Syslog"]
    }
  }

  data_flow {
    streams      = ["Microsoft-Syslog"]
    destinations = ["registros-azure"]
  }
}

resource "azurerm_monitor_data_collection_rule_association" "motor" {
  name                    = "asociacion-motor-telemetria"
  target_resource_id      = module.compute.vm_id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.aplicacion.id

  depends_on = [
    azurerm_virtual_machine_extension.monitor
  ]
}
