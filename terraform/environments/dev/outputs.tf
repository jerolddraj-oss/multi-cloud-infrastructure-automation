output "resource_group_name" {
  value = data.azurerm_resource_group.existing.name
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.main.name
}

output "vm_public_ip" {
  value = azurerm_public_ip.main.ip_address
}

output "vm_private_ip" {
  value = azurerm_network_interface.main.private_ip_address
}

output "ssh_command" {
  value = "ssh ${var.admin_username}@${azurerm_public_ip.main.ip_address}"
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
  value = azurerm_key_vault_secret.admin_password.name
}

this_is_a_deliberate_test_error
