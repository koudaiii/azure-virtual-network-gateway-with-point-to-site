# tenant_id, resource_group_name, location, subscription_id
variable "tenant_id" {
  description = "The Azure AD tenant ID"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  default     = "pocpp"
  type        = string
}

variable "location" {
  description = "Azure region to deploy resources"
  default     = "japaneast"
  type        = string
}

variable "subscription_id" {
  description = "The Azure subscription ID"
  type        = string
}
