variable "vms" {
  description = "Map of Linux Virtual Machines to provision. Supply admin_password via Key Vault (key_vault_name + admin_password_secret_name)."
  type = map(object({
    name                            = string
    location                        = string
    resource_group_name             = string
    size                            = string
    admin_username                  = string
    nic_name                        = string
    admin_password                  = optional(string)
    key_vault_name                  = optional(string)
    key_vault_resource_group_name   = optional(string)
    admin_password_secret_name      = optional(string)
    enable_system_assigned_identity = optional(bool, false)
    tags                            = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for k, v in var.vms :
      v.size == trimspace(v.size) && length(v.size) > 0
    ])
    error_message = "VM size must be non-empty and must not contain leading or trailing whitespace."
  }

  validation {
    condition = alltrue([
      for k, v in var.vms :
      (v.key_vault_name == null) == (v.admin_password_secret_name == null)
    ])
    error_message = "key_vault_name and admin_password_secret_name must both be set or both be null."
  }

  validation {
    condition = alltrue([
      for k, v in var.vms :
      (v.key_vault_name != null && v.admin_password_secret_name != null) || v.admin_password != null
    ])
    error_message = "Every VM must reference a Key Vault secret (key_vault_name + admin_password_secret_name) or supply admin_password."
  }
}
