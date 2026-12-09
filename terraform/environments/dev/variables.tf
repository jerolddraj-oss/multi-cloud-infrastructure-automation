variable "subscription_id" {
  description = "Azure subscription ID used by the GitHub Actions OIDC identity."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Resource group for the dev Linux VM stack."
  type        = string
  default     = "rg-multicloud-automation-dev"
}

variable "vm_name" {
  description = "Linux VM name."
  type        = string
  default     = "vm-linux-dev-01"
}

variable "vm_size" {
  description = "Azure VM size."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Local Linux administrator username."
  type        = string
  default     = "azureadmin"
}

variable "key_vault_name_suffix" {
  description = "Short suffix for the globally unique Key Vault name."
  type        = string
  default     = "dev"
}
