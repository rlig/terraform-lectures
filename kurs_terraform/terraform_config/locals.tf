locals {
  # 1. READ & PARSE YAML
  # 'file' reads the text, 'yamldecode' turns it into a Terraform Object
  raw_config = yamldecode(file(var.config_file))

  # 2. EXTRACT GLOBALS (Syntactic Sugar)
  rg_name  = local.raw_config.resource_group_name
  location = local.raw_config.location
  prefix   = local.raw_config.student_prefix

  # 3. TRANSFORM SUBNETS (List -> Map)
  # 'for' loop transforms the list into a map for easier lookup by name
  subnets_map = {
    for subnet in local.raw_config.subnets : 
    subnet.name => subnet 
  }

  # 4. TRANSFORM VMs (Complex Map Object)
  # We validate the inputs here or reshape them if needed
  vms = local.raw_config.virtual_machines
}
