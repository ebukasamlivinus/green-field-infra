resource "azurerm_network_security_group" "tier" {
  for_each            = local.subnets
  name                = "nsg-greenfield-${each.key}"
  location            = azurerm_resource_group.greenfield.location
  resource_group_name = azurerm_resource_group.greenfield.name
}
resource "azurerm_subnet_network_security_group_association" "tier" {
  for_each                  = local.subnets
  subnet_id                 = azurerm_subnet.tier[each.key].id
  network_security_group_id = azurerm_network_security_group.tier[each.key].id
}

locals {
  inbound_rules = {
    web-http  = { tier = "web", source = "Internet", port = "80", priority = 100 }
    web-https = { tier = "web", source = "Internet", port = "443", priority = 110 }
    app-web   = { tier = "app", source = local.subnets.web, port = "8080", priority = 100 }
    db-app    = { tier = "db", source = local.subnets.app, port = "5432", priority = 100 }
    mgmt-ssh  = { tier = "mgmt", source = var.admin_cidr, port = "22", priority = 100 }
    web-admin = { tier = "web", source = local.subnets.mgmt, port = "22", priority = 120 }
    app-admin = { tier = "app", source = local.subnets.mgmt, port = "22", priority = 120 }
    db-admin  = { tier = "db", source = local.subnets.mgmt, port = "22", priority = 120 }
  }
}

resource "azurerm_network_security_rule" "allow" {
  for_each                    = local.inbound_rules
  name                        = each.key
  priority                    = each.value.priority
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = each.value.port
  source_address_prefix       = each.value.source
  destination_address_prefix  = local.subnets[each.value.tier]
  resource_group_name         = azurerm_resource_group.greenfield.name
  network_security_group_name = azurerm_network_security_group.tier[each.value.tier].name
}

resource "azurerm_network_security_rule" "deny_other" {
  for_each                    = local.subnets
  name                        = "deny-other-inbound"
  priority                    = 4000
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.greenfield.name
  network_security_group_name = azurerm_network_security_group.tier[each.key].name
}
