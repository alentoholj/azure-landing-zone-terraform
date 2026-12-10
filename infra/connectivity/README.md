# Connectivity stack

Deploys the hub virtual network of a hub-and-spoke topology into the dedicated
connectivity subscription with the
[ALZ hub-and-spoke connectivity pattern module](https://registry.terraform.io/modules/Azure/avm-ptn-alz-connectivity-hub-and-spoke-vnet/azurerm/latest)
(`Azure/avm-ptn-alz-connectivity-hub-and-spoke-vnet/azurerm`).

| | |
| --- | --- |
| State key | `connectivity.tfstate` |
| Subscription | Connectivity subscription, placed in `crp-connectivity` by the [governance stack](../governance/README.md) |
| Deployed by | `connectivity` job in [Terraform CI](../../.github/workflows/terraform-ci.yml) |
| Runs | After governance, in parallel with management |

## What is deployed

| Resource | Name |
| --- | --- |
| Resource group | `rg-crp-connectivity-hub-weu` |
| Hub virtual network | `vnet-crp-hub-weu` (`10.0.0.0/22`, West Europe) |

## IP address plan

| Range | Use |
| --- | --- |
| `10.0.0.0/16` | West Europe hub region (planning range only) |
| `10.0.0.0/22` | Hub virtual network, the first `/22` of the region range |
| `10.1.0.0/16` and up | Reserved for spoke virtual networks (landing zones) |

The module always carves a `/22` hub out of `default_hub_address_space`, so that
value must be larger than `/22`; it is set to the region's `/16`. The module
plans the hub subnets inside `10.0.0.0/22` (firewall `/26`, firewall
management `/26`, Bastion `/26`, gateway `/27`, DNS resolver `/28`), so each
fits when its feature is enabled. With every feature off, the hub has no
subnets yet.

## Deliberately disabled

The module enables all of these by default. They are switched off in
[`main.tf`](main.tf) and should be enabled one at a time, on purpose. Prices are
rough monthly figures; check the Azure pricing calculator. Billing is hourly,
so a short test followed by a destroy costs only the hours used.

| Feature | Rough cost | Enable when |
| --- | --- | --- |
| DDoS Protection plan | ~2,700 EUR | Never for a PoC |
| Azure Firewall + policy | Basic ~300 EUR, Standard ~900 EUR+ | Spokes need inspected egress or east-west traffic |
| VPN gateway | ~130 EUR+ | Site-to-site or point-to-site VPN |
| ExpressRoute gateway | ~130 EUR+ (plus a circuit) | An ExpressRoute circuit exists |
| Bastion | ~130 EUR+ | VMs need browser-based RDP/SSH |
| Private DNS resolver + DNS security policy | ~180 EUR per endpoint | On-premises DNS integration |
| Private DNS zones (about 80) | ~35 EUR | First private endpoint is deployed |
| NAT gateway | ~30 EUR + data | Controlled outbound IP without a firewall |
| AVM telemetry | Free | Not needed |

## Notes

- **Resource providers**: a new subscription has none registered, so the
  `azurerm` provider registers only `Microsoft.Network` (see
  [`provider.tf`](provider.tf)). This happens during `plan`.
- **Permissions**: the pipeline identity needs Owner on the connectivity
  subscription.
- **Spokes** are not part of this stack. Landing zone virtual networks belong in
  their own stacks and peer to the hub using `hub_virtual_network_resource_ids`.
- **Destroy**: destroy this stack before governance. Firewalls and gateways,
  once enabled, take 30 to 45 minutes to create or delete.

## Inputs in CI

| Terraform variable | Source |
| --- | --- |
| `connectivity_subscription_id` | GitHub variable `CONNECTIVITY_SUBSCRIPTION_ID` (environment `crp-caf`) |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.12.0, < 2.0.0 |
| <a name="requirement_azapi"></a> [azapi](#requirement\_azapi) | ~> 2.12 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.35 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 4.81.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_connectivity"></a> [connectivity](#module\_connectivity) | Azure/avm-ptn-alz-connectivity-hub-and-spoke-vnet/azurerm | 0.18.4 |

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_resource_group.hub](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_connectivity_subscription_id"></a> [connectivity\_subscription\_id](#input\_connectivity\_subscription\_id) | ID of the dedicated connectivity subscription that hosts the hub virtual network. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_hub_resource_group_name"></a> [hub\_resource\_group\_name](#output\_hub\_resource\_group\_name) | Name of the hub resource group. |
| <a name="output_hub_virtual_network_names"></a> [hub\_virtual\_network\_names](#output\_hub\_virtual\_network\_names) | Names of the hub virtual networks, by hub key. |
| <a name="output_hub_virtual_network_resource_ids"></a> [hub\_virtual\_network\_resource\_ids](#output\_hub\_virtual\_network\_resource\_ids) | Resource IDs of the hub virtual networks, by hub key. Spokes peer to these. |
<!-- END_TF_DOCS -->
