variable "connectivity_subscription_id" {
  type        = string
  description = "ID of the dedicated connectivity subscription that hosts the hub virtual network."

  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.connectivity_subscription_id))
    error_message = "connectivity_subscription_id must be a lowercase subscription GUID."
  }
}
