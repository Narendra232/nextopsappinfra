output "server_ids" {
  description = "Map of PostgreSQL Flexible Server keys to resource IDs."
  value       = { for k, v in azurerm_postgresql_flexible_server.psql : k => v.id }
}

output "server_fqdns" {
  description = "Map of PostgreSQL Flexible Server keys to FQDNs."
  value       = { for k, v in azurerm_postgresql_flexible_server.psql : k => v.fqdn }
}

output "server_names" {
  description = "Map of PostgreSQL Flexible Server keys to server names."
  value       = { for k, v in azurerm_postgresql_flexible_server.psql : k => v.name }
}

output "database_ids" {
  description = "Map of PostgreSQL database keys to resource IDs."
  value       = { for k, v in azurerm_postgresql_flexible_server_database.dbs : k => v.id }
}
