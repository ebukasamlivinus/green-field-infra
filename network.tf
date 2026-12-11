resource "azurerm_virtual_network" "greenfield" {
  name                = "vnet-greenfield-prod"
  location            = azurerm_resource_group.greenfield.location
  resource_group_name = azurerm_resource_group.greenfield.name
  address_space       = ["10.20.0.0/16"]
}

resource "azurerm_subnet" "tier" {
  for_each             = local.subnets
  name                 = "snet-greenfield-${each.key}"
  resource_group_name  = azurerm_resource_group.greenfield.name
  virtual_network_name = azurerm_virtual_network.greenfield.name
  address_prefixes     = [each.value]
}
