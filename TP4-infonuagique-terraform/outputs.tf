# Identifiant du reseau virtuel 1
output "vnet1_id" {
  description = "ID du reseau vnet-tardi1"
  value       = azurerm_virtual_network.vnet1.id
}

# Identifiant du reseau virtuel 2
output "vnet2_id" {
  description = "ID du reseau vnet-tardi2"
  value       = azurerm_virtual_network.vnet2.id
}

# Adresse IP privee de la VM
output "vm_private_ip" {
  description = "Adresse IP privee de tardi-app-vm"
  value       = azurerm_network_interface.vm_nic.private_ip_address
}

# Identifiant de la table de routage
output "route_table_id" {
  description = "ID de la table de routage"
  value       = azurerm_route_table.rt.id
}

# Nom de la zone DNS privee
output "private_dns_zone" {
  description = "Nom de la zone DNS privee"
  value       = azurerm_private_dns_zone.dns.name
}

# Nom d'utilisateur de la VM
output "vm_admin_username" {
  description = "Utilisateur administrateur de la VM"
  value       = var.admin-username
}

# Mot de passe de la VM (masque ; affichage : terraform output -raw vm_admin_password)
output "vm_admin_password" {
  description = "Mot de passe administrateur genere"
  value       = random_password.password.result
  sensitive   = true
}
