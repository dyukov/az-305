terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }
}

# The subscription comes from ARM_SUBSCRIPTION_ID.
provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "lab" {
  name     = "rg-az305-lab00-tf"
  location = "northeurope"

  tags = {
    project = "az-305"
    lab     = "00-azure-foundations"
  }
}

# A virtual network has no hourly charge, which makes it a safe first resource.
# Its region differs from the group's region on purpose.
# West Europe refused new customers when this lab was first run.
resource "azurerm_virtual_network" "lab" {
  name                = "vnet-lab00"
  resource_group_name = azurerm_resource_group.lab.name
  location            = "swedencentral"
  address_space       = ["10.0.0.0/16"]
  tags                = azurerm_resource_group.lab.tags
}

output "vnet_id" {
  value = azurerm_virtual_network.lab.id
}
