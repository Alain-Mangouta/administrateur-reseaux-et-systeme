variable "rg-name" {
  type        = string
  default     = "rg-TP4"
  description = "nom du groupe de ressource"
}

variable "rg-location" {
  type        = string
  default     = "northcentralus"
  description = "la region de deploiement"
}

variable "rg-vnet-tardi1" {
  type        = string
  default     = "vnet-tardi1"
  description = "nom de reseau virtuel 1"
}

variable "rg-vnet-tardi2" {
  type        = string
  default     = "vnet-tardi2"
  description = "nom de reseau virtuel 2"
}

variable "rg-subnet1" {
  type        = string
  default     = "vmsubnet"
  description = "sous-reseaux 1"
}

variable "rg-subnet2" {
  type        = string
  default     = "storagesubnet"
  description = "sous-reseaux 2"
}

variable "peering" {
  type        = string
  default     = "vnet-tardi1-to-vnet-tardi2"
  description = "nom du peering"
}

variable "Routage" {
  type        = string
  default     = "TP-routage"
  description = "nom de la table de routage"
}

variable "appliance_ip" {
  description = "Adresse IP de l'appliance virtuelle fictive"
  type        = string
  default     = "10.3.2.100"
}

variable "Machine-virtuelle" {
  type        = string
  default     = "tardi-app-vm"
  description = "nom de la machine virtuelle"
}

variable "admin-username" {
  type        = string
  default     = "tardiadmin"
  description = "nom d'utilisateur administrateur de la VM"
}

variable "zone-DNS-privee" {
  type        = string
  default     = "tardi.local.net"
  description = "nom de la zone DNS privée"
}
