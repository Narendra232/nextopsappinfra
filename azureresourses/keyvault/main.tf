resource "azurerm_key_vault" "kv" {
  for_each = var.keyvaults

  name                          = each.value.name
  location                      = each.value.location
  resource_group_name           = each.value.resource_group_name
  tenant_id                     = coalesce(each.value.tenant_id, data.azurerm_client_config.current.tenant_id)
  sku_name                      = each.value.sku_name
  rbac_authorization_enabled    = each.value.rbac_authorization_enabled
  soft_delete_retention_days    = each.value.soft_delete_retention_days
  purge_protection_enabled      = each.value.purge_protection_enabled
  public_network_access_enabled = each.value.public_network_access_enabled

  enabled_for_deployment          = each.value.enabled_for_deployment
  enabled_for_disk_encryption     = each.value.enabled_for_disk_encryption
  enabled_for_template_deployment = each.value.enabled_for_template_deployment

  dynamic "network_acls" {
    for_each = each.value.network_acls != null ? [each.value.network_acls] : []
    content {
      bypass                     = network_acls.value.bypass
      default_action             = network_acls.value.default_action
      ip_rules                   = network_acls.value.ip_rules
      virtual_network_subnet_ids = network_acls.value.virtual_network_subnet_ids
    }
  }

  tags = each.value.tags
}

resource "azurerm_role_assignment" "kv_secrets_officer" {
  for_each = {
    for k, v in var.keyvaults : k => v
    if v.assign_deployer_secrets_officer
  }

  scope                = azurerm_key_vault.kv[each.key].id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_role_assignment" "kv_secrets_user" {
  for_each = var.secret_user_role_assignments

  scope                = azurerm_key_vault.kv[each.value.key_vault_key].id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = each.value.principal_id
}

resource "random_password" "secret_value" {
  for_each = {
    for k, v in var.kv_secrets : k => v
    if v.generate_random
  }

  length           = each.value.password_length
  special          = each.value.password_special
  override_special = each.value.password_override_special
  min_lower        = each.value.password_min_lower
  min_upper        = each.value.password_min_upper
  min_numeric      = each.value.password_min_numeric
  min_special      = each.value.password_min_special
}

resource "azurerm_key_vault_secret" "secrets" {
  for_each = var.kv_secrets

  name            = each.value.name
  key_vault_id    = azurerm_key_vault.kv[each.value.key_vault_key].id
  value           = each.value.generate_random ? random_password.secret_value[each.key].result : var.kv_secret_values[each.key]
  content_type    = each.value.content_type
  expiration_date = each.value.expiration_date
  tags            = each.value.tags

  depends_on = [
    azurerm_role_assignment.kv_secrets_officer
  ]
}
