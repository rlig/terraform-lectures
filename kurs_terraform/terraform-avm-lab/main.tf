# 1. READ Existing Resource Group (Instead of creating one)
data "azurerm_resource_group" "this" {
  name = var.resource_group_name
}

# 2. Get Client Config (Needed for Key Vault RBAC)
data "azurerm_client_config" "current" {}

# 3. Random String (For unique names)
resource "random_string" "suffix" {
  length  = 4
  special = false
  upper   = false
}

# 4. Log Analytics Workspace (AVM Module)
module "avm_law" {
  source  = "Azure/avm-res-operationalinsights-workspace/azurerm"
  version = "0.4.2"

  name                = "${var.name_prefix}-law-${random_string.suffix.result}"
  location            = data.azurerm_resource_group.this.location
  resource_group_name = data.azurerm_resource_group.this.name
  
  log_analytics_workspace_sku = "PerGB2018"
}

# 5. Virtual Network (AVM Module)
module "avm_vnet" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "0.8.1"

  name                = "${var.name_prefix}-vnet"
  location            = data.azurerm_resource_group.this.location
  resource_group_name = data.azurerm_resource_group.this.name
  address_space       = ["10.0.0.0/16"]

  subnets = {
    subnet0 = {
      name             = "vm-subnet"
      address_prefixes = ["10.0.1.0/24"]
    }
  }
}

# 6. Key Vault (AVM Module)
module "avm_kv" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "0.10.0"

  name                = "${var.name_prefix}-kv-${random_string.suffix.result}"
  location            = data.azurerm_resource_group.this.location
  resource_group_name = data.azurerm_resource_group.this.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  
  # Allow public access for learning purposes
  network_acls = null 

  # RBAC Assignment (Works because we gave them User Access Admin!)
  role_assignments = {
    self_admin = {
      role_definition_id_or_name = "Key Vault Administrator"
      principal_id               = data.azurerm_client_config.current.object_id
    }
  }
}

# Generate SSH key locally (Terraform manages it)
resource "tls_private_key" "vm_ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# 7. Virtual Machine (AVM Module)
module "avm_vm" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "0.19.1"

  name                = "${var.name_prefix}-vm"
  location            = data.azurerm_resource_group.this.location
  resource_group_name = data.azurerm_resource_group.this.name
  os_type             = "Linux"
  sku_size            = var.vm_size
  zone                = 1

   encryption_at_host_enabled = false

  source_image_reference = {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }

  # FIXED: Proper list structure for admin_ssh_keys
  admin_username                  = "azureadmin"
  disable_password_authentication = true
  
  admin_ssh_keys = [
    {
      public_key = tls_private_key.vm_ssh.public_key_openssh
      username   = "azureadmin"
    }
  ]

  network_interfaces = {
    nic1 = {
      name = "${var.name_prefix}-nic"
      ip_configurations = {
        config1 = {
          name                          = "internal"
          private_ip_subnet_resource_id = module.avm_vnet.subnets["subnet0"].resource_id
        }
      }
    }
  }
}
