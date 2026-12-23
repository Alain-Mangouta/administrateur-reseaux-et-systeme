# 02 – Topologie du réseau

## 1. Présentation

Ce projet consiste à mettre en place une architecture réseau comprenant plusieurs routeurs et commutateurs afin d'assurer la communication entre différents réseaux locaux (VLAN).

L'architecture utilise deux routeurs principaux (R1 et R2) pour assurer la redondance des passerelles grâce au protocole HSRP.

![Vérification EtherChannel sur S2](../images/01-1-topologie-logique-réseau.png)

![Vérification EtherChannel sur S2](../images/01-topologie-reseau.png)

## 2. Équipements utilisés

| Équipement | Rôle |
|---|---|
| R1 | Routeur principal et passerelle HSRP |
| R2 | Routeur secondaire et passerelle HSRP |
| R-FAI | Routeur représentant le fournisseur d'accès Internet |
| S1 | Commutateur principal |
| S2 | Deuxième commutateur |
| S3 | Commutateur d'accès des équipements |
| PC-A | Ordinateur du VLAN 10 |
| PC-B | Ordinateur du VLAN 20 |
| SRV-DHCP / OPNsense | Serveur de services réseau |

## 3. Plan de câblage

| Liaison | Interfaces | Type de connexion |
|---|---|---|
| R1 ↔ R-FAI | G0/0 ↔ G0/0 | Routage |
| R2 ↔ R-FAI | G0/0 ↔ G0/1 | Routage |
| R1 ↔ S1 | G0/1 ↔ Gi0/1 | Trunk 802.1Q |
| R2 ↔ S2 | G0/1 ↔ Gi0/1 | Trunk 802.1Q |
| S1 ↔ S2 | Fa0/1-2 ↔ Fa0/1-2 | EtherChannel LACP |
| S1 ↔ S3 | Fa0/3-4 ↔ Fa0/1-2 | EtherChannel PAgP |
| S2 ↔ S3 | Fa0/3 ↔ Fa0/3 | Trunk |
| S3 ↔ PC-A | Fa0/4 | Accès VLAN 10 |
| S3 ↔ PC-B | Fa0/5 | Accès VLAN 20 |
| S3 ↔ Serveur | Fa0/6 | Accès VLAN 30 |

## 4. Technologies utilisées

- VLAN : segmentation logique du réseau.
- Trunk 802.1Q : transport de plusieurs VLAN sur une liaison.
- EtherChannel : regroupement de plusieurs liens physiques.
- LACP : protocole de négociation EtherChannel.
- PAgP : protocole Cisco de négociation EtherChannel.
- HSRP : redondance de passerelle.
- Rapid PVST+ : prévention des boucles réseau.

## 5. Objectifs de l'architecture

- Séparer les utilisateurs selon leurs VLAN.
- Assurer la communication entre les différents réseaux.
- Mettre en place une redondance des passerelles.
- Améliorer la disponibilité des liaisons entre commutateurs.
- Faciliter l'administration et la maintenance du réseau.
