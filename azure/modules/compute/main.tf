resource "azurerm_public_ip" "nat" {
  name                = "pip-nat-parcial"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Project = "Parcial-Redes"
  }
}

resource "azurerm_nat_gateway" "principal" {
  name                = "nat-parcial-azure"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "Standard"

  tags = {
    Project = "Parcial-Redes"
  }
}

resource "azurerm_nat_gateway_public_ip_association" "principal" {
  nat_gateway_id       = azurerm_nat_gateway.principal.id
  public_ip_address_id = azurerm_public_ip.nat.id
}

resource "azurerm_subnet_nat_gateway_association" "principal" {
  subnet_id      = var.processing_subnet_id
  nat_gateway_id = azurerm_nat_gateway.principal.id

  depends_on = [
    azurerm_nat_gateway_public_ip_association.principal
  ]
}

resource "azurerm_network_interface" "procesamiento" {
  name                = "nic-procesamiento"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ip-privada"
    subnet_id                     = var.processing_subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = "172.16.16.40"
  }

  tags = {
    Project = "Parcial-Redes"
  }
}

resource "azurerm_linux_virtual_machine" "procesamiento" {
  custom_data = base64encode(templatefile("${path.module}/bootstrap.sh.tftpl", {
    app_base64          = filebase64("${path.module}/app/motor.py")
    requirements_base64 = filebase64("${path.module}/app/requirements.txt")
  }))

  name                = "vm-procesamiento"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = "Standard_B2als_v2"
  admin_username      = "azureuser"

  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.procesamiento.id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  identity {
    type = "SystemAssigned"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 30
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  depends_on = [
    azurerm_subnet_nat_gateway_association.principal
  ]

  tags = {
    Project   = "Parcial-Redes"
    ManagedBy = "Terraform"
  }
}
