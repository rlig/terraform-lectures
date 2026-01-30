# 1. Resource Group Data Source
data "azurerm_resource_group" "this" {
  name = "rg-student-01" # REPLACE WITH YOUR RG
}

# 2. Virtual Network
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-cidr-demo-rafal"
  location            = data.azurerm_resource_group.this.location
  resource_group_name = data.azurerm_resource_group.this.name
  address_space       = [var.vnet_cidr]
}

# 3. Dynamic Subnets using 'for_each' and 'cidrsubnet'
resource "azurerm_subnet" "dynamic_subnets" {
  # We loop over the LIST of names (frontend, backend...)
  # We use 'each.key' as the name
  # We use 'each.value' (index) to calculate the IP
  for_each = {
    for idx, name in var.subnet_names : 
    name => idx 
  }

  name                 = each.key
  resource_group_name  = data.azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.vnet.name

  # THE MATH MAGIC:
  # cidrsubnet("10.0.0.0/16", 8, 0) -> 10.0.0.0/24
  # cidrsubnet("10.0.0.0/16", 8, 1) -> 10.0.1.0/24
  # cidrsubnet("10.0.0.0/16", 8, 2) -> 10.0.2.0/24
  address_prefixes = [
    cidrsubnet(var.vnet_cidr, var.subnet_newbits, each.value)
  ]
}

