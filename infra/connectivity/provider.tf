# All resources in this stack live in the dedicated connectivity subscription.
# A new subscription has no resource providers registered, so register only
# the one this stack uses.
provider "azurerm" {
  subscription_id = var.connectivity_subscription_id
  features {}

  resource_provider_registrations = "none"
  resource_providers_to_register = [
    "Microsoft.Network",
  ]
}

provider "azapi" {
  subscription_id = var.connectivity_subscription_id
}
