# Configuration des routeurs Cisco

## 1. Présentation

Cette section présente les configurations réalisées sur les routeurs Cisco R1, R2 et R-FAI dans le cadre du TP3.

Les principales notions abordées sont :

- Router-on-a-Stick et encapsulation 802.1Q.
- Configuration HSRP version 2.
- Relais DHCP.
- Routage statique.
- Routes statiques flottantes.
- Routes récapitulatives.
- Routage dynamique avec RIP version 2.

## 2. Plan d'adressage des routeurs

### 2.1 Liaisons entre les routeurs

| Équipement | Interface | Adresse IP | Masque |
|---|---|---|---|
| R1 | G0/0 | 198.51.100.2 | 255.255.255.252 |
| R-FAI | G0/0 | 198.51.100.1 | 255.255.255.252 |
| R2 | G0/0 | 198.51.100.6 | 255.255.255.252 |
| R-FAI | G0/1 | 198.51.100.5 | 255.255.255.252 |
| R-FAI | Loopback0 | 203.0.113.1 | 255.255.255.0 |

La Loopback0 de R-FAI représente un réseau Internet simulé dans le laboratoire.

### 2.2 Configuration des interfaces de R-FAI

```cisco
hostname R-FAI

interface GigabitEthernet0/0
 description LIEN vers R1
 ip address 198.51.100.1 255.255.255.252
 no shutdown

interface GigabitEthernet0/1
 description LIEN vers R2
 ip address 198.51.100.5 255.255.255.252
 no shutdown

interface Loopback0
 description INTERNET SIMULE
 ip address 203.0.113.1 255.255.255.0
```

## 3. Configuration des sous-interfaces et des VLAN

Les routeurs R1 et R2 utilisent des sous-interfaces pour communiquer avec plusieurs VLAN à travers une seule interface physique.

Cette technique est appelée Router-on-a-Stick.

Le protocole 802.1Q permet d'identifier les VLAN transportés sur la liaison trunk.

### 3.1 Configuration de R1

L'interface physique G0/1 est reliée au commutateur S1.

```cisco
interface GigabitEthernet0/1
 description TRUNK vers S1
 no shutdown
```

Configuration des sous-interfaces :

```cisco
interface GigabitEthernet0/1.10
 encapsulation dot1Q 10
 ip address 172.20.9.253 255.255.254.0

interface GigabitEthernet0/1.20
 encapsulation dot1Q 20
 ip address 172.20.10.125 255.255.255.128

interface GigabitEthernet0/1.30
 encapsulation dot1Q 30
 ip address 172.20.11.29 255.255.255.224

interface GigabitEthernet0/1.40
 encapsulation dot1Q 40
 ip address 172.20.10.253 255.255.255.128

interface GigabitEthernet0/1.99
 encapsulation dot1Q 99
 ip address 172.20.11.45 255.255.255.240
```

### 3.2 Configuration de R2

L'interface physique G0/1 est reliée au commutateur S2.

```cisco
interface GigabitEthernet0/1
 description TRUNK vers S2
 no shutdown
```

Configuration des sous-interfaces :

```cisco
interface GigabitEthernet0/1.10
 encapsulation dot1Q 10
 ip address 172.20.9.252 255.255.254.0

interface GigabitEthernet0/1.20
 encapsulation dot1Q 20
 ip address 172.20.10.124 255.255.255.128

interface GigabitEthernet0/1.30
 encapsulation dot1Q 30
 ip address 172.20.11.28 255.255.255.224

interface GigabitEthernet0/1.40
 encapsulation dot1Q 40
 ip address 172.20.10.252 255.255.255.128

interface GigabitEthernet0/1.99
 encapsulation dot1Q 99
 ip address 172.20.11.44 255.255.255.240
```

## 4. Configuration HSRP version 2

### 4.1 Présentation de HSRP

HSRP (Hot Standby Router Protocol) est un protocole de redondance qui permet à plusieurs routeurs de partager une passerelle virtuelle.

Un routeur joue le rôle Active et assure le transfert du trafic. L'autre joue le rôle Standby et peut prendre le relais si le routeur actif devient indisponible.

Les ordinateurs utilisent l'adresse virtuelle HSRP comme passerelle par défaut.

### 4.2 Plan d'adressage HSRP

| VLAN | Passerelle virtuelle | Adresse R1 | Adresse R2 | Routeur actif prévu |
|---|---|---|---|---|
| 10 | 172.20.9.254 | 172.20.9.253 | 172.20.9.252 | R1 |
| 20 | 172.20.10.126 | 172.20.10.125 | 172.20.10.124 | R2 |
| 30 | 172.20.11.30 | 172.20.11.29 | 172.20.11.28 | R1 |
| 40 | 172.20.10.254 | 172.20.10.253 | 172.20.10.252 | R2 |
| 99 | 172.20.11.46 | 172.20.11.45 | 172.20.11.44 | R1 |

### 4.3 Configuration HSRP sur R1

On utilise HSRP version 2 sur chaque sous-interface.

```cisco
interface GigabitEthernet0/1.10
 standby version 2
 standby 10 ip 172.20.9.254
 standby 10 priority 150
 standby 10 preempt

interface GigabitEthernet0/1.20
 standby version 2
 standby 20 ip 172.20.10.126

interface GigabitEthernet0/1.30
 standby version 2
 standby 30 ip 172.20.11.30
 standby 30 priority 150
 standby 30 preempt

interface GigabitEthernet0/1.40
 standby version 2
 standby 40 ip 172.20.10.254

interface GigabitEthernet0/1.99
 standby version 2
 standby 99 ip 172.20.11.46
 standby 99 priority 150
 standby 99 preempt
```

### 4.4 Configuration HSRP sur R2

Sur R2, les priorités sont inversées pour les VLAN 20 et 40.

```cisco
interface GigabitEthernet0/1.10
 standby version 2
 standby 10 ip 172.20.9.254

interface GigabitEthernet0/1.20
 standby version 2
 standby 20 ip 172.20.10.126
 standby 20 priority 150
 standby 20 preempt

interface GigabitEthernet0/1.30
 standby version 2
 standby 30 ip 172.20.11.30

interface GigabitEthernet0/1.40
 standby version 2
 standby 40 ip 172.20.10.254
 standby 40 priority 150
 standby 40 preempt

interface GigabitEthernet0/1.99
 standby version 2
 standby 99 ip 172.20.11.46
```

**À retenir :**

- La priorité HSRP par défaut est 100.
- Une priorité de 150 permet au routeur de devenir actif si les autres conditions sont réunies.
- `preempt` permet à un routeur prioritaire de reprendre son rôle actif lorsqu'il revient.
- L'adresse virtuelle reste identique même lorsque le routeur actif change.

## 5. Configuration du relais DHCP

Le relais DHCP permet de transmettre les demandes DHCP des clients vers un serveur situé dans un autre réseau.

Dans ce TP, le serveur OPNsense possède l'adresse `172.20.11.2` dans le VLAN 30.

Configuration sur R1 et R2 :

```cisco
interface GigabitEthernet0/1.10
 ip helper-address 172.20.11.2

interface GigabitEthernet0/1.20
 ip helper-address 172.20.11.2

interface GigabitEthernet0/1.40
 ip helper-address 172.20.11.2
```

Les VLAN 10, 20 et 40 utilisent le relais DHCP. Le VLAN 30 contient directement le serveur.

## 6. Routage statique

### 6.1 Présentation

Le routage statique consiste à configurer manuellement les routes dans la table de routage d'un équipement.

L'administrateur indique au routeur le réseau de destination et le prochain saut.

Dans ce TP, R1 et R2 utilisent une route par défaut vers R-FAI.

### 6.2 Route par défaut sur R1

```cisco
interface GigabitEthernet0/0
 description LIEN FAI PRINCIPAL vers R-FAI G0/0
 ip address 198.51.100.2 255.255.255.252
 no shutdown

ip route 0.0.0.0 0.0.0.0 198.51.100.1
```

Cette route indique à R1 d'envoyer vers R-FAI les paquets destinés aux réseaux inconnus.

### 6.3 Route par défaut sur R2

```cisco
interface GigabitEthernet0/0
 description LIEN FAI SECONDAIRE vers R-FAI G0/1
 ip address 198.51.100.6 255.255.255.252
 no shutdown

ip route 0.0.0.0 0.0.0.0 198.51.100.5
```

## 7. Configuration des routes flottantes

### 7.1 Présentation

Une route flottante est une route de secours qui possède une distance administrative supérieure à celle de la route principale.

Dans ce TP, la route statique principale possède une distance administrative de 1, tandis que la route flottante utilise une distance administrative de 10.

La route de secours est utilisée lorsque la route principale disparaît de la table de routage.

### 7.2 Route flottante sur R1

```cisco
ip route 0.0.0.0 0.0.0.0 172.20.11.44 10
```

Le prochain saut `172.20.11.44` correspond à l'adresse réelle de R2 dans le VLAN 99.

### 7.3 Route flottante sur R2

```cisco
ip route 0.0.0.0 0.0.0.0 172.20.11.45 10
```

Le prochain saut `172.20.11.45` correspond à l'adresse réelle de R1 dans le VLAN 99.

## 8. Route récapitulative

### 8.1 Présentation

Une route récapitulative permet de représenter plusieurs réseaux avec une seule route.

Au lieu de configurer une route pour chaque VLAN, on utilise un bloc d'adresses qui englobe tous les sous-réseaux internes.

Dans ce TP, le bloc d'adresses utilisé est :

- Adresse réseau : `172.20.8.0`
- Préfixe : `/22`
- Masque : `255.255.252.0`
- Plage couverte : `172.20.8.0` à `172.20.11.255`

Cette route englobe les VLAN du réseau interne.

### 8.2 Configuration sur R-FAI

Route principale vers R1 :

```cisco
ip route 172.20.8.0 255.255.252.0 198.51.100.2
```

Route flottante vers R2 :

```cisco
ip route 172.20.8.0 255.255.252.0 198.51.100.6 10
```

La première route est prioritaire. La deuxième sert de secours si la première disparaît de la table de routage.

## 9. Routage dynamique avec RIP version 2

### 9.1 Présentation de RIP

RIP (Routing Information Protocol) est un protocole de routage dynamique qui permet aux routeurs d'échanger automatiquement leurs informations de routage.

RIPv2 apporte notamment :

- Le support du VLSM et du CIDR.
- L'envoi du masque de sous-réseau dans les mises à jour.
- L'authentification des mises à jour.
- La désactivation du résumé automatique avec `no auto-summary`.

RIP utilise le nombre de sauts (*hop count*) comme métrique. Sa limite est de 15 sauts ; 16 représente un réseau inaccessible.

**Important :** RIP n'était pas le protocole utilisé dans la configuration de routage statique originale du TP3. Les exemples suivants constituent une configuration complémentaire pour apprendre le routage dynamique.

### 9.2 Configuration de RIP sur R1

```cisco
router rip
 version 2
 no auto-summary
 passive-interface default
 no passive-interface g0/0
 no passive-interface g0/1.99
 network 172.20.0.0
 network 198.51.100.0
```

### 9.3 Configuration de RIP sur R2

```cisco
router rip
 version 2
 no auto-summary
 passive-interface default
 no passive-interface g0/0
 no passive-interface g0/1.99
 network 172.20.0.0
 network 198.51.100.0
```

### 9.4 Configuration de RIP sur R-FAI

```cisco
router rip
 version 2
 no auto-summary
 passive-interface default
 no passive-interface g0/0
 no passive-interface g0/1
 network 198.51.100.0
 network 203.0.113.0
```

### 9.5 Explication des commandes RIP

| Commande | Fonction |
|---|---|
| `router rip` | Active le processus RIP. |
| `version 2` | Active RIPv2. |
| `no auto-summary` | Désactive le résumé automatique des réseaux. |
| `network` | Active RIP sur les interfaces correspondant au réseau indiqué. |
| `passive-interface default` | Empêche l'envoi des mises à jour RIP sur toutes les interfaces par défaut. |
| `no passive-interface` | Autorise les échanges RIP sur les interfaces désignées. |

Dans cet exemple, les interfaces des VLAN utilisateurs restent passives : elles peuvent annoncer leurs réseaux sans envoyer de mises à jour RIP aux équipements clients.

Les échanges RIP sont autorisés sur les liens entre les routeurs et sur le VLAN 99 entre R1 et R2.

### 9.6 Vérification de RIP

Commandes utiles :

```cisco
show ip protocols
show ip route
show ip route rip
show ip rip database
```

Pour observer les mises à jour RIP en temps réel :

```cisco
debug ip rip
```

Pour arrêter le débogage :

```cisco
undebug all
```

**Attention :** cette configuration RIP est un scénario d'apprentissage distinct. Il ne faut pas simplement l'ajouter aux routes statiques du TP3 en supposant qu'elle les remplacera. Une route statique vers une même destination est généralement préférée à une route RIP, car sa distance administrative est de 1 contre 120 pour RIP.

## 10. Commandes de vérification générales

| Commande | Utilité |
|---|---|
| `show ip interface brief` | Vérifier l'état des interfaces. |
| `show running-config` | Afficher la configuration active. |
| `show ip route` | Afficher la table de routage. |
| `show standby brief` | Vérifier HSRP. |
| `show ip protocols` | Vérifier les protocoles de routage. |
| `show interfaces trunk` | Vérifier les trunks sur les commutateurs. |
| `ping` | Tester la connectivité. |
| `traceroute` | Observer le chemin emprunté par les paquets. |

## 11. Tests de résilience et de connectivité

Les tests à réaliser comprennent :

- Vérifier la communication entre les différents VLAN.
- Vérifier l'accès au serveur DHCP.
- Tester la passerelle virtuelle HSRP.
- Déconnecter un routeur pour observer le basculement HSRP.
- Vérifier les routes principales et les routes de secours.
- Vérifier la communication avec le réseau simulant Internet.

Les résultats réels doivent être ajoutés après l'exécution des tests.

## 12. Limites et améliorations possibles

- Les routes statiques nécessitent une configuration manuelle.
- Les routes flottantes ne détectent pas nécessairement une panne située au-delà d'une interface qui reste active.
- RIP est limité à 15 sauts et converge généralement moins rapidement que des protocoles plus récents.
- Les configurations de routage doivent être testées séparément avant leur utilisation dans un environnement réel.

## 13. Conclusion

Ce TP permet de comprendre le fonctionnement du routage inter-VLAN, de la redondance HSRP, du routage statique, des routes flottantes et des routes récapitulatives.

L'étude complémentaire de RIPv2 permet également de comprendre comment les routeurs peuvent échanger automatiquement leurs routes.
