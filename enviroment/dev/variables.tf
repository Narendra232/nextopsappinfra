variable "rgs" {
  type = map(object({
    name     = string
    location = string
  }))
}

variable "vnets" {
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    address_space       = list(string)
  }))
}

variable "subnets" {
  type = map(object({
    name                 = string
    location             = string
    resource_group_name  = string
    virtual_network_name = string
    address_prefixes     = list(string)
  }))
}

variable "ips" {
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    allocation_method   = string
  }))

  validation {
    condition = alltrue([
      for k, v in var.ips :
      contains(["Static", "Dynamic"], v.allocation_method)
    ])
    error_message = "allocation_method must be 'Static' or 'Dynamic'."
  }
}

variable "nics" {
  type = map(object({
    name                          = string
    location                      = string
    resource_group_name           = string
    virtual_network_name          = string
    name_ip_configuration         = string
    subnet_name                   = string
    private_ip_address_allocation = string
    pip_name                      = string
  }))
}

variable "keyvaults" {
  description = "Map of Azure Key Vaults to provision using RBAC authorization."
  type = map(object({
    name                            = string
    location                        = string
    resource_group_name             = string
    tenant_id                       = optional(string)
    sku_name                        = optional(string, "standard")
    rbac_authorization_enabled      = optional(bool, true)
    soft_delete_retention_days      = optional(number, 7)
    purge_protection_enabled        = optional(bool, true)
    public_network_access_enabled   = optional(bool, true)
    enabled_for_deployment          = optional(bool, false)
    enabled_for_disk_encryption     = optional(bool, false)
    enabled_for_template_deployment = optional(bool, false)
    assign_deployer_secrets_officer = optional(bool, true)
    network_acls = optional(object({
      bypass                     = optional(string, "AzureServices")
      default_action             = optional(string, "Allow")
      ip_rules                   = optional(list(string), [])
      virtual_network_subnet_ids = optional(list(string), [])
    }))
    tags = optional(map(string), {})
  }))
}

variable "kv_secrets" {
  description = "Map of Key Vault secrets to generate and store."
  type = map(object({
    key_vault_key             = string
    name                      = string
    content_type              = optional(string, "password")
    expiration_date           = optional(string)
    generate_random           = optional(bool, true)
    password_length           = optional(number, 24)
    password_special          = optional(bool, true)
    password_override_special = optional(string, "!#$%&*()-_=+[]{}<>:?")
    password_min_lower        = optional(number, 2)
    password_min_upper        = optional(number, 2)
    password_min_numeric      = optional(number, 2)
    password_min_special      = optional(number, 2)
    tags                      = optional(map(string), {})
  }))
  default = {}
}

variable "kv_secret_values" {
  description = "Sensitive map of secret keys to values for entries in kv_secrets where generate_random = false."
  type        = map(string)
  sensitive   = true
  default     = {}
}

variable "secret_user_role_assignments" {
  description = "Optional map of RBAC role assignments granting 'Key Vault Secrets User' (e.g., for VM Managed Identities)."
  type = map(object({
    key_vault_key = string
    principal_id  = string
  }))
  default = {}
}

variable "vms" {
  description = "Map of Linux Virtual Machines to provision. Credentials are fetched from Azure Key Vault."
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
}

variable "postgresql_servers" {
  description = "Map of Azure PostgreSQL Flexible Servers to provision. Credentials are fetched from Azure Key Vault."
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
}
