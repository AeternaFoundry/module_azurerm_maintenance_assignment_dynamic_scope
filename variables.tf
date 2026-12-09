variable "maintenance_assignment_dynamic_scopes" {
  description = <<EOT
Map of maintenance_assignment_dynamic_scopes, attributes below
Required:
    - maintenance_configuration_id
    - name
    - filter (block):
        - locations (optional)
        - os_types (optional)
        - resource_groups (optional)
        - resource_types (optional)
        - tag_filter (optional)
        - tags (optional, block):
            - tag (required)
            - values (required)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    maintenance_configuration_id = string
    name                         = string
    filter = object({
      locations       = optional(list(string))
      os_types        = optional(list(string))
      resource_groups = optional(list(string))
      resource_types  = optional(list(string))
      tag_filter      = optional(string)
      tags = optional(list(object({
        tag    = string
        values = list(string)
      })))
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.maintenance_assignment_dynamic_scopes : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.maintenance_assignment_dynamic_scopes : (
        v.filter.os_types == null || (alltrue([for x in v.filter.os_types : contains([for v in ["Linux", "Windows"] : lower(v)], lower(x))]))
      )
    ])
    error_message = "must be one of: Linux, Windows"
  }
  validation {
    condition = alltrue([
      for k, v in var.maintenance_assignment_dynamic_scopes : (
        v.filter.resource_types == null || (alltrue([for x in v.filter.resource_types : contains([for v in ["Microsoft.Compute/virtualMachines", "Microsoft.HybridCompute/machines"] : lower(v)], lower(x))]))
      )
    ])
    error_message = "must be one of: Microsoft.Compute/virtualMachines, Microsoft.HybridCompute/machines"
  }
  validation {
    condition = alltrue([
      for k, v in var.maintenance_assignment_dynamic_scopes : (
        v.filter.tags == null || alltrue([for item in v.filter.tags : (length(item.tag) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.maintenance_assignment_dynamic_scopes : (
        v.filter.tag_filter == null || (contains([for v in ["All", "Any"] : lower(v)], lower(v.filter.tag_filter)))
      )
    ])
    error_message = "must be one of: All, Any"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

