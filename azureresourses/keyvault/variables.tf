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

  validation {
    condition = alltrue([
      for k, v in var.keyvaults :
      can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", v.name)) && !strcontains(v.name, "--")
    ])
    error_message = "Key Vault name must be 3-24 characters long, start with a letter, end with a letter or digit, contain only alphanumerics and hyphens, and have no consecutive hyphens."
  }

  validation {
    condition = alltrue([
      for k, v in var.keyvaults :
      contains(["standard", "premium"], v.sku_name)
    ])
    error_message = "Key Vault sku_name must be either 'standard' or 'premium'."
  }

  validation {
    condition = alltrue([
      for k, v in var.keyvaults :
      v.soft_delete_retention_days >= 7 && v.soft_delete_retention_days <= 90
    ])
    error_message = "soft_delete_retention_days must be between 7 and 90."
  }
}

variable "kv_secrets" {
  description = "Map of Key Vault secrets to create. Set generate_random = true to auto-generate strong passwords via random_password."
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

  validation {
    condition = alltrue([
      for k, v in var.kv_secrets :
      can(regex("^[a-zA-Z0-9-]{1,127}$", v.name))
    ])
    error_message = "Key Vault secret name must be 1-127 characters and contain only alphanumeric characters and hyphens."
  }

  validation {
    condition = alltrue([
      for k, v in var.kv_secrets :
      contains(keys(var.keyvaults), v.key_vault_key)
    ])
    error_message = "Every secret's key_vault_key must match a key in var.keyvaults."
  }

  validation {
    condition = alltrue([
      for k, v in var.kv_secrets :
      v.password_length >= 12 && v.password_length <= 72
    ])
    error_message = "password_length must be between 12 and 72 characters to satisfy both Azure Linux VM and PostgreSQL password requirements."
  }
}

variable "kv_secret_values" {
  description = "Sensitive map of secret keys to values for entries in kv_secrets where generate_random = false."
  type        = map(string)
  sensitive   = true
  default     = {}

  validation {
    condition = alltrue([
      for k, v in var.kv_secrets :
      v.generate_random || contains(keys(var.kv_secret_values), k)
    ])
    error_message = "Every secret in kv_secrets with generate_random = false must have a matching key in kv_secret_values."
  }
}

variable "secret_user_role_assignments" {
  description = "Optional map of RBAC role assignments granting 'Key Vault Secrets User' (e.g., for VM Managed Identities)."
  type = map(object({
    key_vault_key = string
    principal_id  = string
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.secret_user_role_assignments :
      contains(keys(var.keyvaults), v.key_vault_key)
    ])
    error_message = "Every role assignment's key_vault_key must match a key in var.keyvaults."
  }
}
