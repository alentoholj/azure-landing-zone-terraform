# The platform subscriptions were created directly in their management groups,
# so the placements already exist in Azure. Adopt them into state instead of
# creating them. Each block is a no-op once its import has been applied and can
# be removed then; remove them before any destroy and redeploy.
import {
  to = module.governance.azapi_resource.subscription_placement["management"]
  id = "/providers/Microsoft.Management/managementGroups/crp-management/subscriptions/${var.management_subscription_id}"
}

import {
  to = module.governance.azapi_resource.subscription_placement["connectivity"]
  id = "/providers/Microsoft.Management/managementGroups/crp-connectivity/subscriptions/${var.connectivity_subscription_id}"
}
