# 06 — Services réseau

## 1. Présentation

Cette section présente les services réseau utilisés dans l'architecture Cisco du TP3.

Les principaux éléments documentés sont :
- Le service DHCP.
- Le serveur OPNsense.
- Le relais DHCP sur les routeurs Cisco.
- La distribution automatique des paramètres IP aux postes clients.

## 2. Serveur DHCP

Le service DHCP permet d'attribuer automatiquement aux équipements clients leurs paramètres réseau.

Dans cette architecture, le serveur DHCP est associé au réseau du VLAN 30.

**Informations du serveur :**

| Paramètre | Valeur |
|---|---|
| Adresse IP | 172.20.11.2 |
| VLAN | 30 — SERVEURS |
| Masque | 255.255.255.224 |
| Passerelle | 172.20.11.30 |

## 3. Fonctionnement du relais DHCP

Les messages DHCP sont normalement diffusés dans le réseau local. Les routeurs ne transmettent pas automatiquement ces diffusions entre les sous-réseaux.

La commande `ip helper-address` permet de relayer les requêtes DHCP vers le serveur situé dans un autre VLAN.

Configuration utilisée sur les sous-interfaces concernées de R1 et R2 :

```bash
interface g0/1.10
 ip helper-address 172.20.11.2

interface g0/1.20
 ip helper-address 172.20.11.2

interface g0/1.40
 ip helper-address 172.20.11.2
```

Le relais DHCP est configuré sur les VLAN 10, 20 et 40.

Il n'est pas nécessaire sur le VLAN 30 puisque le serveur DHCP se trouve directement dans ce réseau.

## 4. Fonctionnement général

Le processus DHCP suit quatre étapes :

1. **Discover** : le client recherche un serveur DHCP.
2. **Offer** : le serveur propose une adresse IP.
3. **Request** : le client demande cette adresse.
4. **Acknowledge** : le serveur confirme l'attribution.

Ce processus est appelé DORA.

## 5. Vérification du service DHCP

Sur un poste Windows :

```bash
ipconfig /all
```

Pour demander une nouvelle adresse :

```bash
ipconfig /release
ipconfig /renew
```

Pour vérifier la connectivité avec le serveur :

```bash
ping 172.20.11.2
```

Sur les routeurs Cisco :

```bash
show running-config | include helper-address
```

Cette commande permet de vérifier les adresses des serveurs DHCP configurées comme relais.

## 6. Informations à compléter

Les éléments suivants pourront être ajoutés après vérification de la configuration du serveur :

- Les plages d'adresses DHCP distribuées.
- Les durées des baux DHCP.
- Les exclusions d'adresses.
- Les paramètres DNS distribués aux clients.
- Les captures d'écran de la configuration DHCP.

## 7. Conclusion

Le service DHCP simplifie l'administration du réseau en attribuant automatiquement les paramètres IP aux postes clients.

Le relais DHCP permet aux clients situés dans différents VLAN de communiquer avec un serveur DHCP centralisé.
