resource "azurerm_resource_group" "rg_pair" {
  for_each = {
    "eastus"    = "eastus"
    "centralus" = "centralus"
  }

  name     = "${var.name_prefix}-${each.key}"
  location = each.value
  tags     = var.tags
}