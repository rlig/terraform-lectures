output "calculated_network_layout" {
  description = "The resulting IP map"
  value = {
    for subnet in azurerm_subnet.dynamic_subnets :
    subnet.name => subnet.address_prefixes[0]
  }
}
