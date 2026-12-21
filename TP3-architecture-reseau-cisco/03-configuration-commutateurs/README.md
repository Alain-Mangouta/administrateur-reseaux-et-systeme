# Configuration des commutateurs Cisco

## 1. Présentation du projet

Cette partie présente la configuration des trois commutateurs Cisco (S1, S2 et S3) utilisés dans le TP3 d'architecture réseau réalisé au Cégep Limoilou, dans le cadre de ma formation en administration et sécurité des réseaux informatiques.

L'objectif est de mettre en place une infrastructure réseau segmentée, sécurisée et résiliente.

Les principales configurations réalisées sont :

- Création et gestion des VLAN.
- Configuration du protocole VTP.
- Administration sécurisée avec SSH.
- Configuration des liaisons trunk 802.1Q.
- Agrégation des liens avec EtherChannel.
- Prévention des boucles avec Rapid PVST+.
- Protection des ports avec PortFast, BPDU Guard et Port Security.
- Désactivation des ports inutilisés.

## 2. Technologies et protocoles utilisés

| Technologie | Fonction |
|---|---|
| VLAN | Segmentation logique du réseau |
| VTP | Propagation des informations VLAN |
| SSH | Administration sécurisée à distance |
| 802.1Q | Transport de plusieurs VLAN sur un trunk |
| EtherChannel | Regroupement de plusieurs liens physiques |
| LACP | Agrégation de liens selon un standard ouvert |
| PAgP | Agrégation de liens propriétaire Cisco |
| Rapid PVST+ | Prévention des boucles réseau |
| PortFast | Activation rapide des ports d'accès |
| BPDU Guard | Protection contre le branchement accidentel d'un commutateur |
| Port Security | Contrôle des adresses MAC sur les ports |

## 3. Création des VLAN

Les VLAN permettent de diviser le réseau physique en plusieurs réseaux logiques indépendants.

Les VLAN utilisés dans le TP3 sont les suivants :

| VLAN | Nom | Fonction |
|---|---|---|
| 10 | EMPLOYES | Réseau des employés |
| 20 | ADMIN | Réseau administratif |
| 30 | SERVEURS | Réseau des serveurs |
| 40 | INVITES | Réseau des invités |
| 99 | GESTION | Administration des équipements |
| 666 | PARKING | Ports inutilisés |
| 999 | NATIF | VLAN natif des trunks |

### 3.1 Création des VLAN sur S1

S1 joue le rôle de serveur VTP. Les VLAN sont donc créés sur ce commutateur.

```cisco
vlan 10
 name EMPLOYES
vlan 20
 name ADMIN
vlan 30
 name SERVEURS
vlan 40
 name INVITES
vlan 99
 name GESTION
vlan 666
 name PARKING
vlan 999
 name NATIF
```

## 4. Configuration VTP

VTP (VLAN Trunking Protocol) permet de partager les informations relatives aux VLAN entre les commutateurs d'un même domaine.

Dans ce TP :

- S1 est le serveur VTP.
- S2 et S3 sont les clients VTP.
- Le domaine utilisé est `limoilou-tech.lan`.
- La version utilisée est VTP version 2.

### 4.1 Configuration de S1 : serveur VTP

```cisco
vtp domain limoilou-tech.lan
vtp version 2
vtp mode server
vtp password <MOT_DE_PASSE_VTP>
```

### 4.2 Configuration de S2 et S3 : clients VTP

La même configuration est appliquée sur S2 et S3.

```cisco
vtp domain limoilou-tech.lan
vtp version 2
vtp mode client
vtp password <MOT_DE_PASSE_VTP>
```

Les commutateurs clients reçoivent les informations VLAN du serveur S1.

**À retenir :** les commutateurs doivent appartenir au même domaine VTP et utiliser le même mot de passe. Les liaisons trunk doivent également être opérationnelles pour permettre la propagation des informations.

## 5. Configuration SSH

SSH (Secure Shell) permet d'administrer les équipements réseau à distance de manière sécurisée.

Contrairement à Telnet, SSH chiffre les communications.

### 5.1 Configuration SSH

Cette configuration est appliquée sur S1, S2 et S3 en adaptant le nom d'hôte.

Exemple pour S1 :

```cisco
hostname S1
ip domain-name limoilou-tech.lan
crypto key generate rsa modulus 1024
ip ssh version 2
username admin secret <MOT_DE_PASSE_UTILISATEUR>

line vty 0 15
 login local
 transport input ssh
```

### 5.2 Configuration des adresses de gestion

Chaque commutateur possède une adresse IP dans le VLAN 99.

**S1 :**

```cisco
interface vlan 99
 description GESTION
 ip address 172.20.11.33 255.255.255.240
 no shutdown
ip default-gateway 172.20.11.46
```

**S2 :**

```cisco
interface vlan 99
 description GESTION
 ip address 172.20.11.34 255.255.255.240
 no shutdown
ip default-gateway 172.20.11.46
```

**S3 :**

```cisco
interface vlan 99
 description GESTION
 ip address 172.20.11.35 255.255.255.240
 no shutdown
ip default-gateway 172.20.11.46
```

L'adresse `172.20.11.46` correspond à la passerelle virtuelle HSRP du VLAN 99.

## 6. Configuration des liaisons trunk

Une liaison trunk permet de transporter plusieurs VLAN sur une même liaison physique entre deux équipements réseau.

Exemple de configuration sur S1, vers le routeur R1 :

```cisco
interface GigabitEthernet0/1
 description TRUNK vers R1 G0/1
 switchport mode trunk
 switchport nonegotiate
 switchport trunk native vlan 999
 switchport trunk allowed vlan 10,20,30,40,99
 no shutdown
```

Les mêmes paramètres de VLAN natif et de VLAN autorisés sont appliqués aux autres liaisons trunk, en adaptant les interfaces.

**Explication des commandes :**

- `switchport mode trunk` : configure le port en mode trunk.
- `switchport nonegotiate` : désactive la négociation DTP.
- `switchport trunk native vlan 999` : définit le VLAN 999 comme VLAN natif.
- `switchport trunk allowed vlan` : limite les VLAN autorisés sur la liaison.

## 7. Configuration EtherChannel

EtherChannel permet de regrouper plusieurs liens physiques pour former une seule liaison logique.

Cette technique augmente la capacité de transmission et permet de conserver une liaison si l'un des câbles du groupe tombe en panne.

Deux protocoles sont utilisés dans ce TP : LACP et PAgP.

### 7.1 EtherChannel Po1 avec LACP

Le groupe Po1 relie S1 à S2.

**Sur S1 :**

```cisco
interface range FastEthernet0/1 - 2
 description TRUNK vers S2 Po1 (LACP)
 channel-group 1 mode active

interface Port-channel1
 description TRUNK vers S2 Po1 (LACP)
 switchport mode trunk
 switchport nonegotiate
 switchport trunk native vlan 999
 switchport trunk allowed vlan 10,20,30,40,99
```

**Sur S2 :**

```cisco
interface range FastEthernet0/1 - 2
 description TRUNK vers S1 Po1 (LACP)
 channel-group 1 mode passive

interface Port-channel1
 description TRUNK vers S1 Po1 (LACP)
 switchport mode trunk
 switchport nonegotiate
 switchport trunk native vlan 999
 switchport trunk allowed vlan 10,20,30,40,99
```

### 7.2 EtherChannel Po2 avec PAgP

Le groupe Po2 relie S1 à S3.

**Sur S1 :**

```cisco
interface range FastEthernet0/3 - 4
 description TRUNK vers S3 Po2 (PAgP)
 channel-group 2 mode desirable

interface Port-channel2
 description TRUNK vers S3 Po2 (PAgP)
 switchport mode trunk
 switchport nonegotiate
 switchport trunk native vlan 999
 switchport trunk allowed vlan 10,20,30,40,99
```

**Sur S3 :**

```cisco
interface range FastEthernet0/1 - 2
 description TRUNK vers S1 Po2 (PAgP)
 channel-group 2 mode auto

interface Port-channel2
 description TRUNK vers S1 Po2 (PAgP)
 switchport mode trunk
 switchport nonegotiate
 switchport trunk native vlan 999
 switchport trunk allowed vlan 10,20,30,40,99
```

**À retenir :**

- LACP utilise les modes `active` et `passive`.
- PAgP utilise les modes `desirable` et `auto`.
- Au moins un côté doit proposer activement la formation du groupe.

## 8. Configuration Rapid PVST+

Rapid PVST+ est un protocole qui permet d'éviter les boucles de niveau 2 dans un réseau commuté.

Il détermine les chemins actifs et bloque les chemins redondants lorsque cela est nécessaire.

### 8.1 Activation sur les commutateurs

Sur S1, S2 et S3 :

```cisco
spanning-tree mode rapid-pvst
```

### 8.2 Répartition des ponts racines

**Sur S1 :**

```cisco
spanning-tree vlan 10,30,99 root primary
spanning-tree vlan 20,40 root secondary
```

**Sur S2 :**

```cisco
spanning-tree vlan 20,40 root primary
spanning-tree vlan 10,30,99 root secondary
```

Cette répartition permet de distribuer les rôles de pont racine entre S1 et S2 selon les VLAN.

## 9. Configuration PortFast et BPDU Guard

Ces mécanismes renforcent la sécurité des ports d'accès et améliorent leur fonctionnement.

### 9.1 PortFast

PortFast permet à un port connecté à un équipement terminal de passer rapidement à l'état de transfert.

Il est principalement utilisé sur les ports connectés aux ordinateurs et aux serveurs.

Exemple :

```cisco
interface FastEthernet0/4
 spanning-tree portfast
```

### 9.2 BPDU Guard

BPDU Guard protège les ports d'accès contre le branchement accidentel d'un autre commutateur.

Lorsqu'un port protégé reçoit une BPDU, il est placé en état `err-disabled`.

Exemple :

```cisco
interface FastEthernet0/4
 spanning-tree bpduguard enable
```

### 9.3 Configuration des ports d'accès sur S3

Les ports utilisés dans le TP3 sont :

| Port | Équipement | VLAN |
|---|---|---|
| Fa0/4 | PC-A | 10 |
| Fa0/5 | PC-B | 20 |
| Fa0/6 | Serveur OPNsense | 30 |

**Exemple de configuration du port PC-A :**

```cisco
interface FastEthernet0/4
 description ACCES PC-A VLAN 10
 switchport mode access
 switchport access vlan 10
 switchport nonegotiate
 spanning-tree portfast
 spanning-tree bpduguard enable
 no shutdown
```

**Configuration du port PC-B :**

```cisco
interface FastEthernet0/5
 description ACCES PC-B VLAN 20
 switchport mode access
 switchport access vlan 20
 switchport nonegotiate
 spanning-tree portfast
 spanning-tree bpduguard enable
 no shutdown
```

**Configuration du port OPNsense :**

```cisco
interface FastEthernet0/6
 description ACCES OPNsense VLAN 30
 switchport mode access
 switchport access vlan 30
 switchport nonegotiate
 spanning-tree portfast
 spanning-tree bpduguard enable
 no shutdown
```

## 10. Configuration Port Security

Port Security permet de contrôler les adresses MAC autorisées sur un port de commutation.

Dans ce TP, la configuration prévoit :

- Un maximum de deux adresses MAC par port.
- L'apprentissage automatique des adresses MAC avec `sticky`.
- Le mode `restrict` en cas de violation.

Configuration sur S3 :

```cisco
interface range FastEthernet0/4 - 6
 switchport port-security
 switchport port-security maximum 2
 switchport port-security mac-address sticky
 switchport port-security violation restrict
```

**Explication :**

- `maximum 2` : autorise au maximum deux adresses MAC.
- `mac-address sticky` : apprend les adresses MAC et les conserve dans la configuration.
- `violation restrict` : rejette les trames provenant d'adresses non autorisées, tout en gardant le port actif et en enregistrant la violation.

## 11. Désactivation des ports inutilisés

Les ports inutilisés sont placés dans le VLAN 666, nommé PARKING, puis désactivés.

Cette pratique réduit les risques de branchements non autorisés.

Exemple sur S1 :

```cisco
interface range FastEthernet0/5 - 24
 description PARKING - inutilise
 switchport mode access
 switchport access vlan 666
 shutdown
```

Les plages d'interfaces doivent être adaptées à chaque commutateur et à son câblage réel.

## 12. Commandes de vérification

Après les configurations, plusieurs commandes permettent de vérifier le fonctionnement des équipements.

| Commande | Utilité |
|---|---|
| `show vlan brief` | Vérifier les VLAN |
| `show vtp status` | Vérifier VTP |
| `show interfaces trunk` | Vérifier les liaisons trunk |
| `show etherchannel summary` | Vérifier EtherChannel |
| `show spanning-tree` | Vérifier Rapid PVST+ |
| `show spanning-tree interface fa0/4 detail` | Vérifier PortFast et les informations STP du port |
| `show port-security interface fa0/4` | Vérifier Port Security |
| `show interfaces status` | Vérifier l'état des interfaces |
| `show ip interface brief` | Vérifier les interfaces et leurs adresses IP |
| `show ip ssh` | Vérifier SSH |
| `show running-config` | Consulter la configuration active |

## 13. Points importants à retenir

- VTP permet de centraliser la gestion des VLAN.
- SSH sécurise l'administration à distance.
- Le VLAN 99 est réservé à la gestion des commutateurs.
- Le VLAN 999 est utilisé comme VLAN natif.
- EtherChannel regroupe plusieurs liens physiques.
- Rapid PVST+ prévient les boucles réseau.
- PortFast accélère l'activation des ports d'accès.
- BPDU Guard protège les ports d'accès contre les BPDU inattendues.
- Port Security contrôle les adresses MAC.
- Les ports inutilisés sont placés dans le VLAN 666 et désactivés.

## 14. Conclusion

Ce TP m'a permis de mettre en pratique plusieurs notions importantes de la commutation Cisco.

J'ai notamment travaillé sur la segmentation du réseau avec les VLAN, la gestion centralisée avec VTP, l'administration sécurisée avec SSH, l'agrégation de liens avec EtherChannel et la prévention des boucles avec Rapid PVST+.

J'ai également mis en place des mécanismes de protection des ports avec PortFast, BPDU Guard et Port Security.

Ces configurations contribuent à construire une infrastructure réseau mieux organisée, sécurisée et résiliente.
