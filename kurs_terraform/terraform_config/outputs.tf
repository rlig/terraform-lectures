# output "created_vms" {
#   description = "Map of VM names and their Private IPs"
#   value = {
#     for key, vm in module.avm_vm : 
#     key => vm.private_ip_address
#   }
# }

output "subnet_ids" {
  description = "Map of created Subnet IDs"
  value = {
    for key, subnet in module.avm_vnet.subnets :
    key => subnet.resource_id
  }
}
