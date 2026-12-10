locals {
  location = "westeurope"

  # The module always carves a /22 hub out of the region's planning range, so
  # that range must be larger than /22. It takes the first /22 (10.0.0.0/22),
  # and plans the firewall, gateway, Bastion and DNS resolver subnets inside it
  # so they fit when enabled later. Spokes start at 10.1.0.0/16.
  hub_region_address_space = "10.0.0.0/16"
  hub_address_space        = "10.0.0.0/22"
}

# The module expects an existing resource group for the hub.
resource "azurerm_resource_group" "hub" {
  name     = "rg-crp-connectivity-hub-weu"
  location = local.location
}

module "connectivity" {
  source  = "Azure/avm-ptn-alz-connectivity-hub-and-spoke-vnet/azurerm"
  version = "0.18.4"

  location = local.location

  # The DDoS Protection plan costs roughly 2,700 EUR per month; keep it off.
  hub_and_spoke_networks_settings = {
    enabled_resources = {
      ddos_protection_plan = false
    }
  }

  hub_virtual_networks = {
    primary = {
      location                  = local.location
      is_primary                = true
      default_parent_id         = azurerm_resource_group.hub.id
      default_hub_address_space = local.hub_region_address_space

      hub_virtual_network = {
        name                          = "vnet-crp-hub-weu"
        address_space                 = [local.hub_address_space]
        route_table_name_firewall     = "rt-crp-hub-fw-weu"
        route_table_name_user_subnets = "rt-crp-hub-std-weu"
      }

      # Paid features are off for the PoC (the module enables them by default),
      # except a Basic firewall for a time-boxed test. See README.md for what
      # each one costs before enabling it.
      enabled_resources = {
        firewall                              = true
        firewall_policy                       = true
        bastion                               = false
        virtual_network_gateway_express_route = false
        virtual_network_gateway_vpn           = false
        private_dns_zones                     = false
        private_dns_resolver                  = false
        dns_resolver_policy                   = false
        nat_gateway                           = false
      }

      # Basic SKU (~300 EUR per month while it exists, billed hourly). Both the
      # firewall and the policy default to Standard in this module, which costs
      # about three times as much, so the SKU is set explicitly on both.
      # Basic requires a management subnet and public IP, which the module adds.
      firewall = {
        name     = "fw-crp-hub-weu"
        sku_tier = "Basic"

        default_ip_configuration = {
          public_ip_config = {
            name = "pip-crp-fw-weu"
          }
        }

        management_ip_configuration = {
          public_ip_config = {
            name = "pip-crp-fw-mgmt-weu"
          }
        }
      }

      firewall_policy = {
        name = "fwp-crp-hub-weu"
        sku  = "Basic"
      }
    }
  }

  # AVM telemetry creates an extra ARM deployment for Microsoft usage tracking.
  enable_telemetry = false
}
