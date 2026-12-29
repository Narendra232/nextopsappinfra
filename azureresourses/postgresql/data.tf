data "azurerm_key_vault" "psql_kv" {
  for_each = {
    for k, v in var.postgresql_servers : k => v
    if v.key_vault_name != null && v.administrator_password_secret_name != null
  }
  name                = each.value.key_vault_name
  resource_group_name = coalesce(each.value.key_vault_resource_group_name, each.value.resource_group_name)
}

data "azurerm_key_vault_secret" "psql_admin_password" {
  for_each = {
    for k, v in var.postgresql_servers : k => v
    if v.key_vault_name != null && v.administrator_password_secret_name != null
  }
  name         = each.value.administrator_password_secret_name
  key_vault_id = data.azurerm_key_vault.psql_kv[each.key].id
}
