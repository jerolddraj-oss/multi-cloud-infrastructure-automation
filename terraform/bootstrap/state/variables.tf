variable "subscription_id" {
  description = "Azure subscription ID."
  type        = string
}

variable "location" {
  description = "Azure region for the Terraform state resources."
  type        = string
  default     = "eastus"
}

variable "state_resource_group_name" {
  description = "Resource group that contains the Terraform state storage account."
  type        = string
  default     = "rg-terraform-state-dev"
}

variable "storage_account_name" {
  description = "Globally unique Azure Storage account name."
  type        = string
  default     = "automationdevtfstate"
}

variable "github_actions_principal_object_id" {
  description = "Object ID of the service principal used by GitHub Actions OIDC."
  type        = string
}
