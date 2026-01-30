variable "resource_group_name" {
  description = "The name of your assigned Resource Group (e.g., rg-student-01)"
  type        = string
}

variable "location" {
  description = "The Azure region (must match your Resource Group)"
  type        = string
  default     = "West Europe"
}

variable "name_prefix" {
  description = "A prefix for all resources (e.g., student01)"
  type        = string
}

variable "vm_size" {
  description = "Size of the VM (Must be B-series for student policy)"
  type        = string
  default     = "Standard_B2s"
}
