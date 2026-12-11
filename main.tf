resource "azurerm_resource_group" "greenfield" {
  name     = "rg-greenfield-prod"
  location = "East US 2"
  tags = {
    environment = "production"
    project     = "greenfield"
    managed_by  = "terraform"
  }
}
