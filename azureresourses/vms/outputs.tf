output "vm_ids" {
  description = "Map of VM keys to resource IDs."
  value       = { for k, v in azurerm_linux_virtual_machine.vms : k => v.id }
}

output "vm_names" {
  description = "Map of VM keys to VM names."
  value       = { for k, v in azurerm_linux_virtual_machine.vms : k => v.name }
}

output "vm_private_ip_addresses" {
  description = "Map of VM keys to private IP addresses."
  value       = { for k, v in azurerm_linux_virtual_machine.vms : k => v.private_ip_address }
}

output "vm_public_ip_addresses" {
  description = "Map of VM keys to public IP addresses."
  value       = { for k, v in azurerm_linux_virtual_machine.vms : k => v.public_ip_address }
}

output "vm_identity_principal_ids" {
  description = "Map of VM keys to SystemAssigned Managed Identity principal IDs (null when disabled)."
  value       = { for k, v in azurerm_linux_virtual_machine.vms : k => try(v.identity[0].principal_id, null) }
}
