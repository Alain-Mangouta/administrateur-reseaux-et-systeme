# ============================================================
# TP4 - Infonuagique I - Banque Tardi
# Étudiant(s) : Alain Mangouta
# ============================================================

# Creation du groupe de ressource
resource "azurerm_resource_group" "rg" {
  name     = var.rg-name
  location = var.rg-location
}

#-----------------------------------------------Exercice 1----------------------------------------------------

# Creation du reseau virtuel tardi 1
resource "azurerm_virtual_network" "vnet1" {
  name                = var.rg-vnet-tardi1
  location            = var.rg-location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]
}

# Creation du sous-reseau vmsubnet dans le reseau tardi 1
resource "azurerm_subnet" "vm-subnet-tardi1" {
  name                 = var.rg-subnet1
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet1.name
  address_prefixes     = ["10.0.1.0/24"]
}

# Creation du sous-reseau storagesubnet dans le reseau tardi 1
resource "azurerm_subnet" "storage-subnet-tardi1" {
  name                 = var.rg-subnet2
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet1.name
  address_prefixes     = ["10.0.2.0/24"]
}

# Creation du reseau virtuel tardi 2
resource "azurerm_virtual_network" "vnet2" {
  name                = var.rg-vnet-tardi2
  location            = var.rg-location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.2.0.0/16"]
}

# Creation du sous-reseau vmsubnet dans le reseau tardi 2
resource "azurerm_subnet" "vm-subnet-tardi2" {
  name                 = var.rg-subnet1
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet2.name
  address_prefixes     = ["10.2.1.0/24"]
}

# Creation du sous-reseau storagesubnet dans le reseau tardi 2
resource "azurerm_subnet" "storage-subnet-tardi2" {
  name                 = var.rg-subnet2
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet2.name
  address_prefixes     = ["10.2.2.0/24"]
}

# Peering vnet1 -> vnet2 (permet aux deux reseaux de communiquer)
resource "azurerm_virtual_network_peering" "peering1" {
  name                      = var.peering
  resource_group_name       = azurerm_resource_group.rg.name
  virtual_network_name      = azurerm_virtual_network.vnet1.name
  remote_virtual_network_id = azurerm_virtual_network.vnet2.id
  allow_forwarded_traffic   = true
}

# Peering vnet2 -> vnet1 (le peering doit exister dans les 2 sens)
resource "azurerm_virtual_network_peering" "peering2" {
  name                      = "vnet-tardi2-to-vnet-tardi1"
  resource_group_name       = azurerm_resource_group.rg.name
  virtual_network_name      = azurerm_virtual_network.vnet2.name
  remote_virtual_network_id = azurerm_virtual_network.vnet1.id
  allow_forwarded_traffic   = true
}

# Table de routage
resource "azurerm_route_table" "rt" {
  name                = var.Routage
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.rg-location
}

# Règle 1 : tout le trafic Internet passe par l'appliance fictive
resource "azurerm_route" "route1" {
  name                   = "vers-internet"
  resource_group_name    = azurerm_resource_group.rg.name
  route_table_name       = azurerm_route_table.rt.name
  address_prefix         = "0.0.0.0/0"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = var.appliance_ip
}

# Règle 2 : trafic vers App Service Canada Central
resource "azurerm_route" "route2" {
  name                   = "vers-appservice-canadacentral"
  resource_group_name    = azurerm_resource_group.rg.name
  route_table_name       = azurerm_route_table.rt.name
  address_prefix         = "AppService.CanadaCentral"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = var.appliance_ip
}

# Règle 3 : trafic vers App Service Canada East
resource "azurerm_route" "route3" {
  name                   = "vers-appservice-canadaeast"
  resource_group_name    = azurerm_resource_group.rg.name
  route_table_name       = azurerm_route_table.rt.name
  address_prefix         = "AppService.CanadaEast"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = var.appliance_ip
}

# Association du routage au sous-reseau vm-subnet-tardi1
resource "azurerm_subnet_route_table_association" "vm-subnet-tardi1" {
  subnet_id      = azurerm_subnet.vm-subnet-tardi1.id
  route_table_id = azurerm_route_table.rt.id
}

# Association du routage au sous-reseau storage-subnet-tardi1
resource "azurerm_subnet_route_table_association" "storage-subnet-tardi1" {
  subnet_id      = azurerm_subnet.storage-subnet-tardi1.id
  route_table_id = azurerm_route_table.rt.id
}

# Association du routage au sous-reseau vm-subnet-tardi2
resource "azurerm_subnet_route_table_association" "vm-subnet-tardi2" {
  subnet_id      = azurerm_subnet.vm-subnet-tardi2.id
  route_table_id = azurerm_route_table.rt.id
}

# Association du routage au sous-reseau storage-subnet-tardi2
resource "azurerm_subnet_route_table_association" "storage-subnet-tardi2" {
  subnet_id      = azurerm_subnet.storage-subnet-tardi2.id
  route_table_id = azurerm_route_table.rt.id
}

#-----------------------------------------------Exercice 2----------------------------------------------------

# Pare-feu (NSG) : SSH et RDP permis, HTTP bloque
resource "azurerm_network_security_group" "vm_nsg" {
  name                = "tardi-app-vm-nsg"
  location            = var.rg-location
  resource_group_name = azurerm_resource_group.rg.name

  # Autorise SSH (port 22)
  security_rule {
    name                       = "autoriser-ssh"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Autorise RDP (port 3389)
  security_rule {
    name                       = "autoriser-rdp"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Bloque HTTP (port 80)
  security_rule {
    name                       = "bloquer-http"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# Carte réseau (NIC) de la VM, branchée sur vmsubnet du vnet-tardi1
resource "azurerm_network_interface" "vm_nic" {
  name                = "tardi-app-vm-nic"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.rg-location

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm-subnet-tardi1.id
    private_ip_address_allocation = "Dynamic"
  }
}

# Attache le pare-feu (NSG) a la carte reseau de la VM
resource "azurerm_network_interface_security_group_association" "vm_nsg_assoc" {
  network_interface_id      = azurerm_network_interface.vm_nic.id
  network_security_group_id = azurerm_network_security_group.vm_nsg.id
}

# Definition du mot de passe administrateur (genere aleatoirement)
resource "random_password" "password" {
  length      = 20
  min_lower   = 1
  min_upper   = 1
  min_special = 1
  min_numeric = 1
  special     = true
}

# Creation de la machine virtuelle Windows Server 2019
resource "azurerm_windows_virtual_machine" "vm" {
  name                  = var.Machine-virtuelle
  computer_name         = var.Machine-virtuelle
  location              = var.rg-location
  resource_group_name   = azurerm_resource_group.rg.name
  network_interface_ids = [azurerm_network_interface.vm_nic.id]
  size                  = "Standard_B1s"

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"
    version   = "latest"
  }

  admin_username = var.admin-username
  admin_password = random_password.password.result
}

#-----------------------------------------------Exercice 3----------------------------------------------------

# Zone DNS privee tardi.local.net
resource "azurerm_private_dns_zone" "dns" {
  name                = var.zone-DNS-privee
  resource_group_name = azurerm_resource_group.rg.name
}

# Lien de la zone DNS avec vnet-tardi1 (enregistrement automatique des VM)
resource "azurerm_private_dns_zone_virtual_network_link" "dns-link1" {
  name                  = "lien-dns-vnet-tardi1"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = azurerm_private_dns_zone.dns.name
  virtual_network_id    = azurerm_virtual_network.vnet1.id
  registration_enabled  = true
}

# Lien de la zone DNS avec vnet-tardi2 (enregistrement automatique des VM)
resource "azurerm_private_dns_zone_virtual_network_link" "dns-link2" {
  name                  = "lien-dns-vnet-tardi2"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = azurerm_private_dns_zone.dns.name
  virtual_network_id    = azurerm_virtual_network.vnet2.id
  registration_enabled  = true
}
