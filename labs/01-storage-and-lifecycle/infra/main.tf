locals {
  tags = {
    project = "az-305"
    lab     = "01-storage-and-lifecycle"
  }
}

# Storage account names are global: 3 to 24 lowercase letters and digits.
resource "random_string" "suffix" {
  length  = 8
  upper   = false
  special = false
}

resource "azurerm_resource_group" "lab" {
  name     = "rg-az305-lab01"
  location = var.location
  tags     = local.tags
}

resource "azurerm_storage_account" "lab" {
  name                = "staz305lab01${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  tags                = local.tags

  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = var.replication_type
  access_tier              = "Hot"

  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }
}

resource "azurerm_storage_container" "product_images" {
  name               = "product-images"
  storage_account_id = azurerm_storage_account.lab.id
}

resource "azurerm_storage_container" "order_exports" {
  name               = "order-exports"
  storage_account_id = azurerm_storage_account.lab.id
}

resource "azurerm_storage_management_policy" "lab" {
  storage_account_id = azurerm_storage_account.lab.id

  # The realistic rule: exports are read for a month, then kept for seven years.
  rule {
    name    = "order-exports-retention"
    enabled = true

    filters {
      blob_types   = ["blockBlob"]
      prefix_match = ["${azurerm_storage_container.order_exports.name}/daily/"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than        = 30
        tier_to_archive_after_days_since_modification_greater_than     = 90
        tier_to_archive_after_days_since_last_tier_change_greater_than = 7
        delete_after_days_since_modification_greater_than              = 2555
      }

      version {
        delete_after_days_since_creation = 90
      }
    }
  }

  # The same mechanism with no waiting period, so the lab shows a result.
  rule {
    name    = "demo-cool-immediately"
    enabled = true

    filters {
      blob_types   = ["blockBlob"]
      prefix_match = ["${azurerm_storage_container.order_exports.name}/demo/"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 0
      }
    }
  }
}
