variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "northeurope"
}

variable "replication_type" {
  description = "Redundancy of the storage account. Archive needs LRS, GRS, or RAGRS."
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS"], var.replication_type)
    error_message = "Use LRS, GRS, or RAGRS. The archive tier is not supported with zone-redundant options."
  }
}
