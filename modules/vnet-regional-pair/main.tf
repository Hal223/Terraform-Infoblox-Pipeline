resource "azurerm_virtual_network" "vnet_pair" {
  # Creates a resource for each entry in the map
  for_each = {
    "eastus"    = "eastus"
    "centralus" = "centralus"
  }

  name                = "${var.vnet_name_prefix}-${each.key}"
  location            = each.value
  resource_group_name = var.resource_group_names[each.key]
  address_space       = [var.address_spaces[each.key]]
  tags                = var.tags
}