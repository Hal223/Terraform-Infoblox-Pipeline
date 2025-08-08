output "vnet_ids" {
  description = "The IDs of the created virtual networks, keyed by region."
  value       = { for region, vnet in azurerm_virtual_network.vnet_pair : region => vnet.id }
}

output "vnet_names" {
  description = "The names of the created virtual networks, keyed by region."
  value       = { for region, vnet in azurerm_virtual_network.vnet_pair : region => vnet.name }
}