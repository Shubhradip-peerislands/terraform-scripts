variable "Environment" {
  type = string
  description = "The environment to deploy to"
  default = "dev"
}
variable "enable_network_rules" {
  type        = bool
  description = "Flag to enable network rules"
  default     = false
}

variable "network_rules_default_action" {
  type        = string
  description = "Default action for network rules"
  default     = "Deny"
}

variable "virtual_network_subnet_ids" {
  type        = list(string)
  description = "List of subnet IDs for network rules"
  default     = []
}

variable "storage_account_name" {
  type        = string
  description = "Name of the storage account"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}

variable "location" {
  type        = string
  description = "Location of the resource"
}

variable "account_tier" {
  type        = string
  description = "Tier of the storage account (Standard or Premium)"
}

variable "account_replication_type" {
  type        = string
  description = "Replication type of the storage account (LRS, ZRS, etc.)"
}

variable "tags" {
  type        = map(string)
  description = "Tags to be applied to the resource"
}

variable "public_network_access_enabled" {}

variable "log_analytics_workspace_id" {
  type        = string
  description = "The ID of the Log Analytics Workspace to send diagnostic logs to. If not provided, diagnostics will not be enabled."
  default     = null
}

#variables for private endpoint 
variable "storage_account_endpoint_name" {
  description = "Name of the private endpoint used for Storage Account"
  type = string 
}

variable "subnet_id" {
  description = "Subnet ID for the private endpoint"
  type = string 
}