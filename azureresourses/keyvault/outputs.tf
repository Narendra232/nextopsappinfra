output "key_vault_ids" {
  description = "Map of Key Vault keys to resource IDs."
  value       = { for k, v in azurerm_key_vault.kv : k => v.id }
}

output "key_vault_names" {
  description = "Map of Key Vault keys to Key Vault names."
  value       = { for k, v in azurerm_key_vault.kv : k => v.name }
}

output "key_vault_uris" {
  description = "Map of Key Vault keys to vault URIs."
  value       = { for k, v in azurerm_key_vault.kv : k => v.vault_uri }
}

output "secret_ids" {
  description = "Map of secret keys to Key Vault secret IDs."
  value       = { for k, v in azurerm_key_vault_secret.secrets : k => v.id }
}

output "secret_versionless_ids" {
  description = "Map of secret keys to versionless Key Vault secret IDs."
  value       = { for k, v in azurerm_key_vault_secret.secrets : k => v.versionless_id }
}

output "secret_names" {
  description = "Map of secret keys to Key Vault secret names."
  value       = { for k, v in azurerm_key_vault_secret.secrets : k => v.name }
}

output "deployer_role_assignment_ids" {
  description = "Map of Key Vault keys to deployer 'Key Vault Secrets Officer' role assignment IDs."
  value       = { for k, v in azurerm_role_assignment.kv_secrets_officer : k => v.id }
}

output "secret_user_role_assignment_ids" {
  description = "Map of role assignment keys to 'Key Vault Secrets User' role assignment IDs."
  value       = { for k, v in azurerm_role_assignment.kv_secrets_user : k => v.id }
}
