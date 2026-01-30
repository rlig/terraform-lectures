variable "vnet_cidr" {
  description = "Base Network CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_names" {
  description = "List of subnets to create"
  type        = list(string)
  default     = ["frontend", "backend", "database", "management", "backup"]
}

# Advanced: Let user decide how small to slice the subnets
variable "subnet_newbits" {
  description = "Bits to add to the VNet CIDR. (e.g., 8 adds to /16 making /24)"
  type        = number
  default     = 8
}
