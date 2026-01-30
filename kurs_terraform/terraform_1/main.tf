# # Use the existing Resource Group you gave them
# data "azurerm_resource_group" "rg" {
#   name = "rg-student-01" # Replace XX with your number
# }

# # Create a simple Virtual Network inside it
# resource "azurerm_virtual_network" "vnet" {
#   name                = "my-terraform-vnet-rafal-${var.environment}"
#   location            = data.azurerm_resource_group.rg.location
#   resource_group_name = data.azurerm_resource_group.rg.name
#   address_space       = ["10.0.0.0/16"]
# }


# resource "terraform_data" "version_tracker" {
#   input = var.app_version
# }

# resource "random_password" "db_pass" {
#   length           = 16
#   special          = true
#   override_special = "!@#$%"

#   # MAGIC TRICK:
#   # This resource has NO direct reference to var.app_version.
#   # But we force it to replace whenever terraform_data changes.
#   lifecycle {
#     replace_triggered_by = [terraform_data.version_tracker]
#   }
# }


module "module_1" {
  source = 
  environment = var.environment
  app_version = var.app_version
}
