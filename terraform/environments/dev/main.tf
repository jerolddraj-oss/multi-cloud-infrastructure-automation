terraform {
  backend "azurerm" {
    resource_group_name  = "rg-jerold"
    storage_account_name = "automationdevtfstate"
    container_name       = "tfstate"
    key                  = "dev/linux-vm.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

provider "random" {}

data "azurerm_resource_group" "existing" {
  name = var.resource_group_name
}

data "azurerm_client_config" "current" {}

resource "random_id" "suffix" {
  byte_length = 4
}

locals {
  name_prefix = "jd-linux-dev"
  tags = {
    environment = "dev"
    workload    = "linux-vm"
    managed_by  = "terraform"
    owner       = "jerold"
  }
}

resource "azurerm_virtual_network" "main" {
  name                = "${local.name_prefix}-vnet"
  address_space       = ["10.40.0.0/16"]
  location            = var.location
  resource_group_name = data.azurerm_resource_group.existing.name
  deliberate_test_argument = "invalid-for-test"
  tags                = local.tags
}

resource "azurerm_subnet" "main" {
  name                 = "snet-linux"
  resource_group_name  = data.azurerm_resource_group.existing.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.40.1.0/24"]
}

resource "azurerm_network_security_group" "main" {
  name                = "${local.name_prefix}-nsg"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.existing.name
  tags                = local.tags

  security_rule {
    name                       = "Allow-SSH-From-Admin-IP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.admin_ssh_cidr
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "main" {
  subnet_id                 = azurerm_subnet.main.id
  network_security_group_id = azurerm_network_security_group.main.id
}

resource "azurerm_public_ip" "main" {
  name                = "${local.name_prefix}-pip"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.existing.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

resource "azurerm_network_interface" "main" {
  name                = "${local.name_prefix}-nic"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.existing.name
  tags                = local.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.main.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.main.id
  }
}

resource "random_password" "admin" {
  length           = 28
  special          = true
  override_special = "!@#%*-_=+?"
}

resource "azurerm_key_vault" "main" {
  name                       = "kv-jdlinux-${random_id.suffix.hex}"
  location                   = var.location
  resource_group_name        = data.azurerm_resource_group.existing.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = true
  rbac_authorization_enabled = true
  tags                       = local.tags
}

resource "azurerm_role_assignment" "kv_secrets_officer" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_key_vault_secret" "admin_username" {
  name         = "linux-vm-admin-username"
  value        = var.admin_username
  key_vault_id = azurerm_key_vault.main.id
  depends_on   = [azurerm_role_assignment.kv_secrets_officer]
}

resource "azurerm_key_vault_secret" "admin_password" {
  name         = "linux-vm-admin-password"
  value        = random_password.admin.result
  key_vault_id = azurerm_key_vault.main.id
  depends_on   = [azurerm_role_assignment.kv_secrets_officer]
}

resource "azurerm_linux_virtual_machine" "main" {
  name                            = var.vm_name
  computer_name                   = var.vm_name
  resource_group_name             = data.azurerm_resource_group.existing.name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  admin_password                  = random_password.admin.result
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.main.id]
  secure_boot_enabled             = true
  vtpm_enabled                    = true

  os_disk {
    name                 = "${var.vm_name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  boot_diagnostics {}

  tags = local.tags

  depends_on = [
    azurerm_key_vault_secret.admin_username,
    azurerm_key_vault_secret.admin_password
  ]
} 

