resource "azurerm_linux_virtual_machine" "vms" {
  for_each                        = var.vms
  name                            = each.value.name
  resource_group_name             = each.value.resource_group_name
  location                        = each.value.location
  size                            = each.value.size
  admin_username                  = each.value.admin_username
  admin_password                  = each.value.admin_password_secret_name != null ? data.azurerm_key_vault_secret.vm_admin_password[each.key].value : each.value.admin_password
  disable_password_authentication = false
  network_interface_ids           = [data.azurerm_network_interface.vm_nic[each.key].id]

  dynamic "identity" {
    for_each = each.value.enable_system_assigned_identity ? [1] : []
    content {
      type = "SystemAssigned"
    }
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = each.value.tags
}
