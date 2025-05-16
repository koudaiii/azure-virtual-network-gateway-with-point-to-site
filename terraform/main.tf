provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
  tenant_id       = var.tenant_id
}

terraform {
  required_version = ">= 1.9, < 2.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.117"
    }
  }
}

locals {
  tags = {
    resourcegroup = var.resource_group_name
    env           = "dev"
    github        = "pocpp/virtualnetworkgateway"
  }
}
