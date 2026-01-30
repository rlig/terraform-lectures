# 1. Resource Group Data Source
data "azurerm_resource_group" "this" {
  name = local.rg_name
}

# 2. Virtual Network (AVM Module)
module "avm_vnet" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "0.8.1"

  name                = "${local.prefix}-vnet-rafal-2"
  location            = data.azurerm_resource_group.this.location
  resource_group_name = data.azurerm_resource_group.this.name
  address_space       = ["10.0.0.0/16"]

  # DYNAMIC LOOP over Subnets
  # We iterate over the map we built in locals.tf
  subnets = {
    for key, subnet in local.subnets_map : 
    key => {
      name             = subnet.name
      address_prefixes = [subnet.cidr]
      
      # Conditional Logic: Only allow outbound if 'allow_internet' is true
      # (Just an example of logic inside a loop)
      default_outbound_access_enabled = subnet.allow_internet
    }
  }
}

# 3. Virtual Machines (Dynamic Creation Loop)
module "avm_vm" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "0.19.1"

  # META-ARGUMENT: for_each
  # Creates one module instance per item in the YAML 'virtual_machines' map
  for_each = local.vms

  name                = "${local.prefix}-${each.key}"
  location            = data.azurerm_resource_group.this.location
  resource_group_name = data.azurerm_resource_group.this.name
  os_type             = each.value.os
  sku_size            = each.value.size
  zone                = 1

  source_image_reference = {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }

  network_interfaces = {
    nic1 = {
      name = "${local.prefix}-${each.key}-nic"
      ip_configurations = {
        config1 = {
          name = "internal"
          # DYNAMIC REFERENCE:
          # Look up the subnet ID from the VNet module using the name defined in YAML
          private_ip_subnet_resource_id = module.avm_vnet.subnets[each.value.subnet].resource_id
        }
      }
    }
  }
}
