resource "azurerm_postgresql_flexible_server" "psql" {
  for_each = var.postgresql_servers

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  version             = each.value.version

  administrator_login = each.value.administrator_login
  administrator_password = (
    each.value.administrator_password_secret_name != null
    ? data.azurerm_key_vault_secret.psql_admin_password[each.key].value
    : (each.value.administrator_password != null ? each.value.administrator_password : var.postgresql_admin_passwords[each.key])
  )

  sku_name   = each.value.sku_name
  storage_mb = each.value.storage_mb

  storage_tier                  = each.value.storage_tier
  auto_grow_enabled             = each.value.auto_grow_enabled
  backup_retention_days         = each.value.backup_retention_days
  geo_redundant_backup_enabled  = each.value.geo_redundant_backup_enabled
  public_network_access_enabled = each.value.delegated_subnet_id != null ? false : each.value.public_network_access_enabled
  delegated_subnet_id           = each.value.delegated_subnet_id
  private_dns_zone_id           = each.value.private_dns_zone_id
  zone                          = each.value.zone

  dynamic "high_availability" {
    for_each = each.value.high_availability != null ? [each.value.high_availability] : []
    content {
      mode                      = high_availability.value.mode
      standby_availability_zone = high_availability.value.standby_availability_zone
    }
  }

  dynamic "maintenance_window" {
    for_each = each.value.maintenance_window != null ? [each.value.maintenance_window] : []
    content {
      day_of_week  = maintenance_window.value.day_of_week
      start_hour   = maintenance_window.value.start_hour
      start_minute = maintenance_window.value.start_minute
    }
  }

  tags = each.value.tags
}

resource "azurerm_postgresql_flexible_server_database" "dbs" {
  for_each = {
    for item in flatten([
      for server_key, server in var.postgresql_servers : [
        for db in server.databases : {
          key        = "${server_key}-${db.name}"
          server_key = server_key
          name       = db.name
          collation  = db.collation
          charset    = db.charset
        }
      ]
    ]) : item.key => item
  }

  name      = each.value.name
  server_id = azurerm_postgresql_flexible_server.psql[each.value.server_key].id
  collation = each.value.collation
  charset   = each.value.charset
}

resource "azurerm_postgresql_flexible_server_firewall_rule" "rules" {
  for_each = {
    for item in flatten([
      for server_key, server in var.postgresql_servers : [
        for rule in server.firewall_rules : {
          key              = "${server_key}-${rule.name}"
          server_key       = server_key
          name             = rule.name
          start_ip_address = rule.start_ip_address
          end_ip_address   = rule.end_ip_address
        }
      ]
    ]) : item.key => item
  }

  name             = each.value.name
  server_id        = azurerm_postgresql_flexible_server.psql[each.value.server_key].id
  start_ip_address = each.value.start_ip_address
  end_ip_address   = each.value.end_ip_address
}
