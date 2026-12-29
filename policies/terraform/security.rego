package terraform.security

import rego.v1

# Deny inbound NSG rules that expose SSH (port 22) to the entire internet
deny contains msg if {
	rc := input.resource_changes[_]
	rc.type == "azurerm_network_security_group"
	some action in rc.change.actions
	action in {"create", "update"}
	rule := rc.change.after.security_rule[_]
	lower(rule.direction) == "inbound"
	lower(rule.access) == "allow"
	rule.destination_port_range == "22"
	rule.source_address_prefix in {"*", "0.0.0.0/0", "Internet"}
	msg := sprintf(
		"NSG '%s' rule '%s' allows SSH (port 22) from '%s'. Restrict ssh_source_address_prefix to a /32 IP.",
		[rc.address, rule.name, rule.source_address_prefix],
	)
}

# Warn when Linux VMs enable password authentication instead of SSH keys
warn contains msg if {
	rc := input.resource_changes[_]
	rc.type == "azurerm_linux_virtual_machine"
	some action in rc.change.actions
	action in {"create", "update"}
	rc.change.after.disable_password_authentication == false
	msg := sprintf(
		"VM '%s' has password authentication enabled. Prefer SSH keys (disable_password_authentication = true).",
		[rc.address],
	)
}

# Warn when a Public IP is provisioned (prefer Azure Bastion / VPN for prod)
warn contains msg if {
	rc := input.resource_changes[_]
	rc.type == "azurerm_public_ip"
	some action in rc.change.actions
	action in {"create", "update"}
	msg := sprintf(
		"Public IP '%s' will be created. Consider removing public exposure in production and using Azure Bastion or VPN.",
		[rc.address],
	)
}
