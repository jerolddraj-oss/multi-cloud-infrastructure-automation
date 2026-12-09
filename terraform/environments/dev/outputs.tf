output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.main.name
}

output "vm_private_ip" {
  value = azurerm_network_interface.vm.private_ip_address
}

output "key_vault_name" {
  value = azurerm_key_vault.main.name
}

output "key_vault_uri" {
  value = azurerm_key_vault.main.vault_uri
}

output "admin_username_secret_name" {
  value = azurerm_key_vault_secret.admin_username.name
}

output "admin_password_secret_name" {
  value     = azurerm_key_vault_secret.admin_password.name
  sensitive = true
}
