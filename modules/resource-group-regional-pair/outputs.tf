output "names" {
  description = "The names of the created resource groups, keyed by region."
  value       = { for region, rg in azurerm_resource_group.rg_pair : region => rg.name }
}

output "ids" {
  description = "The IDs of the created resource groups, keyed by region."
  value       = { for region, rg in azurerm_resource_group.rg_pair : region => rg.id }
}