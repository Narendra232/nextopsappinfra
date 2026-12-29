variable "postgresql_servers" {
  description = "Map of Azure PostgreSQL Flexible Servers to provision."
  type = map(object({
    name                               = string
    resource_group_name                = string
    location                           = string
    version                            = optional(string, "16")
    administrator_login                = string
    administrator_password             = optional(string)
    key_vault_name                     = optional(string)
    key_vault_resource_group_name      = optional(string)
    administrator_password_secret_name = optional(string)
    sku_name                           = optional(string, "B_Standard_B1ms")
    storage_mb                         = optional(number, 32768)
    storage_tier                       = optional(string)
    auto_grow_enabled                  = optional(bool, true)
    backup_retention_days              = optional(number, 7)
    geo_redundant_backup_enabled       = optional(bool, false)
    public_network_access_enabled      = optional(bool, false)
    delegated_subnet_id                = optional(string)
    private_dns_zone_id                = optional(string)
    zone                               = optional(string)
    high_availability = optional(object({
      mode                      = string
      standby_availability_zone = optional(string)
    }))
    maintenance_window = optional(object({
      day_of_week  = optional(number, 0)
      start_hour   = optional(number, 0)
      start_minute = optional(number, 0)
    }))
    databases = optional(list(object({
      name      = string
      collation = optional(string, "en_US.utf8")
      charset   = optional(string, "UTF8")
    })), [])
    firewall_rules = optional(list(object({
      name             = string
      start_ip_address = string
      end_ip_address   = string
    })), [])
    tags = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for k, v in var.postgresql_servers :
      v.backup_retention_days >= 7 && v.backup_retention_days <= 35
    ])
    error_message = "backup_retention_days must be between 7 and 35."
  }

  validation {
    condition = alltrue([
      for k, v in var.postgresql_servers :
      !(v.delegated_subnet_id != null && length(v.firewall_rules) > 0)
    ])
    error_message = "firewall_rules cannot be used when delegated_subnet_id (private VNet access) is configured."
  }

  validation {
    condition = alltrue([
      for k, v in var.postgresql_servers :
      (v.delegated_subnet_id == null) == (v.private_dns_zone_id == null)
    ])
    error_message = "delegated_subnet_id and private_dns_zone_id must both be set or both be null."
  }

  validation {
    condition = alltrue([
      for k, v in var.postgresql_servers :
      v.public_network_access_enabled || length(v.firewall_rules) == 0
    ])
    error_message = "firewall_rules require public_network_access_enabled = true."
  }

  validation {
    condition = alltrue([
      for k, v in var.postgresql_servers :
      (v.key_vault_name == null) == (v.administrator_password_secret_name == null)
    ])
    error_message = "key_vault_name and administrator_password_secret_name must both be set or both be null."
  }
}

variable "postgresql_admin_passwords" {
  description = "Sensitive map of server keys to administrator passwords (used when administrator_password is omitted in postgresql_servers)."
  type        = map(string)
  sensitive   = true
  default     = {}

  validation {
    condition = alltrue([
      for k, v in var.postgresql_servers :
      v.administrator_password != null || (v.key_vault_name != null && v.administrator_password_secret_name != null) || contains(keys(var.postgresql_admin_passwords), k)
    ])
    error_message = "Every server in postgresql_servers must reference a Key Vault secret (key_vault_name + administrator_password_secret_name), define administrator_password, or have a matching key in postgresql_admin_passwords."
  }
}
