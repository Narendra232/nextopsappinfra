data "azurerm_network_interface" "vm_nic" {
  for_each            = var.vms
  name                = each.value.nic_name
  resource_group_name = each.value.resource_group_name
}

data "azurerm_key_vault" "vm_kv" {
  for_each = {
    for k, v in var.vms : k => v
    if v.key_vault_name != null && v.admin_password_secret_name != null
  }
  name                = each.value.key_vault_name
  resource_group_name = coalesce(each.value.key_vault_resource_group_name, each.value.resource_group_name)
}

data "azurerm_key_vault_secret" "vm_admin_password" {
  for_each = {
    for k, v in var.vms : k => v
    if v.key_vault_name != null && v.admin_password_secret_name != null
  }
  name         = each.value.admin_password_secret_name
  key_vault_id = data.azurerm_key_vault.vm_kv[each.key].id
}
