# 2-1Plan d'adressage IPv4 – VLSM

## 1. Présentation

Cette partie du projet consiste à concevoir un plan d'adressage IPv4 en utilisant la technique VLSM (Variable Length Subnet Mask).

L'objectif est de diviser le réseau principal en plusieurs sous-réseaux adaptés aux besoins de chaque département.

## 2. Réseau principal

- Adresse réseau : 172.20.8.0
- Préfixe : /22
- Masque : 255.255.252.0
- Nombre total d'adresses : 1024
- Première adresse : 172.20.8.0
- Dernière adresse : 172.20.11.255

## 3. Tableau des sous-réseaux

| VLAN | Département | Réseau | Masque | Hôtes utilisables |
|---|---|---|---|---:|
| 10 | EMPLOYES | 172.20.8.0/23 | 255.255.254.0 | 510 |
| 20 | ADMIN | 172.20.10.0/25 | 255.255.255.128 | 126 |
| 40 | INVITES | 172.20.10.128/25 | 255.255.255.128 | 126 |
| 30 | SERVEURS | 172.20.11.0/27 | 255.255.255.224 | 30 |
| 99 | GESTION | 172.20.11.32/28 | 255.255.255.240 | 14 |

## 4. Objectifs

- Optimiser l'utilisation des adresses IPv4.
- Éviter le gaspillage d'adresses.
- Séparer les différents départements.
- Faciliter l'administration du réseau.
- Préparer la configuration des VLAN et du routage inter-VLAN.

## 5. Technologies utilisées

- IPv4
- VLSM
- Masques de sous-réseau
- VLAN
- Cisco Packet Tracer

## 6. Conclusion

Le découpage VLSM permet d'attribuer à chaque département un sous-réseau adapté à ses besoins.

Cette organisation constitue la base de la configuration de l'architecture réseau Cisco.
