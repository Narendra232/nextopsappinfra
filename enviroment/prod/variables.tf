variable "rgs" {}
variable "storage" {}
variable "cnt" {}
variable "vnets" {}
variable "subnets" {}
variable "ips" {}
variable "nics" {}
variable "vms" {}
variable "postgresql_servers" {
  description = "Map of Azure PostgreSQL Flexible Servers to provision."
  type = map(object({
    name                          = string
    resource_group_name           = string
    location                      = string
    version                       = optional(string, "16")
    administrator_login           = string
    administrator_password        = optional(string)
    sku_name                      = optional(string, "GP_Standard_D2s_v3")
    storage_mb                    = optional(number, 65536)
    storage_tier                  = optional(string)
    auto_grow_enabled             = optional(bool, true)
    backup_retention_days         = optional(number, 30)
    geo_redundant_backup_enabled  = optional(bool, true)
    public_network_access_enabled = optional(bool, false)
    delegated_subnet_id           = optional(string)
    private_dns_zone_id           = optional(string)
    zone                          = optional(string)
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
}
