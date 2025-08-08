variable "name_prefix" {
  description = "A prefix for the resource group name. The region will be appended."
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the resource groups."
  type        = map(string)
  default     = {}
}