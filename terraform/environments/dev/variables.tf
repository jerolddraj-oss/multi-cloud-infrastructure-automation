variable "subscription_id" {
  description = "Azure subscription ID used by GitHub Actions OIDC."
  type        = string
}

variable "location" {
  description = "Azure region for the Linux VM resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Existing resource group where the VM stack will be deployed."
  type        = string
  default     = "rg-jerold"
}

variable "vm_name" {
  description = "Linux VM name."
  type        = string
  default     = "vm-jd-linux-dev-01"
}

variable "vm_size" {
  description = "Azure Linux VM size."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Local Linux administrator username."
  type        = string
  default     = "azureadmin"
}

variable "admin_ssh_cidr" {
  description = "Public IP/CIDR allowed to connect to SSH. Set this to your own public IP with /32."
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_ssh_cidr, 0))
    error_message = "admin_ssh_cidr must be a valid IPv4 CIDR, for example 203.0.113.10/32."
  }
}

this_is_a_second_deliberate_test_error
