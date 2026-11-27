resource "azurerm_network_security_group" "procesamiento" {

  security_rule {
    name                       = "Permitir-Salida-PostgreSQL"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5432"
    source_address_prefix      = "172.16.16.40/32"
    destination_address_prefix = "172.16.16.64/27"
  }

  security_rule {
    name                       = "Permitir-DNS-Azure"
    priority                   = 110
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "53"
    source_address_prefix      = "*"
    destination_address_prefix = "168.63.129.16/32"
  }

  security_rule {
    name                       = "Permitir-Dependencias-Web"
    priority                   = 120
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["80", "443"]
    source_address_prefix      = "172.16.16.40/32"
    destination_address_prefix = "Internet"
  }

  security_rule {
    name                       = "Denegar-Otras-Salidas"
    priority                   = 4000
    direction                  = "Outbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  name                = "nsg-procesamiento"
  location            = var.location
  resource_group_name = var.resource_group_name

  security_rule {
    name                       = "Permitir-Reenvio-AWS"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8080"
    source_address_prefix      = "172.16.0.40/32"
    destination_address_prefix = "172.16.16.40/32"
  }

  security_rule {
    name                       = "Denegar-Otras-Entradas"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_network_security_group" "almacenamiento" {

  security_rule {
    name                       = "Permitir-Salida-PostgreSQL-Interno"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5432"
    source_address_prefix      = "172.16.16.64/27"
    destination_address_prefix = "172.16.16.64/27"
  }

  security_rule {
    name                       = "Permitir-Almacenamiento-Azure"
    priority                   = 110
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "Storage.NorthCentralUS"
  }

  security_rule {
    name                       = "Permitir-DNS-PostgreSQL"
    priority                   = 120
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "53"
    source_address_prefix      = "*"
    destination_address_prefix = "168.63.129.16/32"
  }

  security_rule {
    name                       = "Denegar-Otras-Salidas-PostgreSQL"
    priority                   = 4000
    direction                  = "Outbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  name                = "nsg-almacenamiento"
  location            = var.location
  resource_group_name = var.resource_group_name

  security_rule {
    name                       = "Permitir-Motor-PostgreSQL"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5432"
    source_address_prefix      = "172.16.16.40/32"
    destination_address_prefix = "172.16.16.64/27"
  }

  security_rule {
    name                       = "Permitir-PostgreSQL-Interno"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5432"
    source_address_prefix      = "172.16.16.64/27"
    destination_address_prefix = "172.16.16.64/27"
  }

  security_rule {
    name                       = "Denegar-Otras-Entradas"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_subnet_network_security_group_association" "procesamiento" {
  subnet_id                 = var.processing_subnet_id
  network_security_group_id = azurerm_network_security_group.procesamiento.id
}

resource "azurerm_subnet_network_security_group_association" "almacenamiento" {
  subnet_id                 = var.database_subnet_id
  network_security_group_id = azurerm_network_security_group.almacenamiento.id
}
