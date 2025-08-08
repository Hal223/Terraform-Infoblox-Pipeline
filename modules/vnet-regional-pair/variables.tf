variable "vnet_name_prefix" {
  description = "A prefix for the VNet name. The region will be appended (e.g., 'app-vnet')."
  type        = string
}

variable "resource_group_names" {
  description = "A map of region names to the target resource group names."
  type        = map(string)
}

variable "address_spaces" {
  description = "A map of region names to the VNet's CIDR block (e.g., {'eastus' = '10.1.0.0/16'})."
  type        = map(string)
}

variable "tags" {
  description = "A map of tags to assign to the VNets."
  type        = map(string)
  default     = {}
}