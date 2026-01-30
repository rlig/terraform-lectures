output "vnet_name" {
  description = "Name of the created VNet"
  value       = module.avm_vnet.name
}

output "vm_name" {
  description = "Name of the created VM"
  value       = module.avm_vm.name
}

output "key_vault_name" {
  description = "Name of the Key Vault containing the SSH key"
  value       = module.avm_kv.name
}

# Output the private key so students can SSH (Lab only!)
output "ssh_private_key" {
  description = "Private SSH key to connect to the VM (Save this!)"
  value       = tls_private_key.vm_ssh.private_key_pem
  sensitive   = true
}

output "ssh_connection_command" {
  description = "Command to connect to the VM"
  value       = "Save the private key and run: ssh -i vm_key.pem azureadmin@<VM_PRIVATE_IP>"
}
