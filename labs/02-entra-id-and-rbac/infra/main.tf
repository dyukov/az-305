data "azurerm_client_config" "current" {}

locals {
  tags = {
    project = "az-305"
    lab     = "02-entra-id-and-rbac"
  }
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "northeurope"
}

resource "random_string" "suffix" {
  length  = 8
  upper   = false
  special = false
}

resource "azurerm_resource_group" "lab" {
  name     = "rg-az305-lab02"
  location = var.location
  tags     = local.tags
}

resource "azurerm_storage_account" "lab" {
  name                = "staz305lab02${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  tags                = local.tags

  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
}

resource "azurerm_storage_container" "orders" {
  name               = "orders"
  storage_account_id = azurerm_storage_account.lab.id
}

resource "azurerm_storage_container" "payroll" {
  name               = "payroll"
  storage_account_id = azurerm_storage_account.lab.id
}

# You, as the person running Terraform, may manage the data in the whole account.
resource "azurerm_role_assignment" "me" {
  scope                = azurerm_storage_account.lab.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}

# The workload may only read, and only in one container.
resource "azurerm_user_assigned_identity" "worker" {
  name                = "id-lab02-worker"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  tags                = local.tags
}

resource "azurerm_role_assignment" "worker" {
  scope                = azurerm_storage_container.orders.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_user_assigned_identity.worker.principal_id
  principal_type       = "ServicePrincipal"
}

# A job no built-in role describes: read and write blobs, but never delete them.
resource "azurerm_role_definition" "operator" {
  name        = "Lab02 Order Operator ${random_string.suffix.result}"
  scope       = azurerm_resource_group.lab.id
  description = "Read and write blobs without permission to delete them."

  permissions {
    actions = [
      "Microsoft.Storage/storageAccounts/read",
      "Microsoft.Storage/storageAccounts/blobServices/containers/read",
    ]
    data_actions = [
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/read",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/write",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/add/action",
    ]
  }

  assignable_scopes = [azurerm_resource_group.lab.id]
}

output "resource_group_name" {
  value = azurerm_resource_group.lab.name
}

output "storage_account_name" {
  value = azurerm_storage_account.lab.name
}

output "storage_account_id" {
  value = azurerm_storage_account.lab.id
}

output "orders_container_id" {
  value = azurerm_storage_container.orders.id
}

output "worker_identity_id" {
  value = azurerm_user_assigned_identity.worker.id
}

output "worker_client_id" {
  value = azurerm_user_assigned_identity.worker.client_id
}

output "operator_role_name" {
  value = azurerm_role_definition.operator.name
}
