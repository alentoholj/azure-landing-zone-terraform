output "hub_resource_group_name" {
  description = "Name of the hub resource group."
  value       = azurerm_resource_group.hub.name
}

output "hub_virtual_network_resource_ids" {
  description = "Resource IDs of the hub virtual networks, by hub key. Spokes peer to these."
  value       = module.connectivity.virtual_network_resource_ids
}

output "hub_virtual_network_names" {
  description = "Names of the hub virtual networks, by hub key."
  value       = module.connectivity.virtual_network_resource_names
}
