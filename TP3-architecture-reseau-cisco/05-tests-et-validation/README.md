# 05 — Tests et validation du réseau

## 1. Objectif

Cette section présente les commandes et les procédures utilisées pour vérifier le fonctionnement du réseau Cisco.

Les tests permettent de contrôler :
- La communication entre les VLAN.
- La connectivité entre les routeurs.
- Le fonctionnement du routage statique.
- La disponibilité de la passerelle HSRP.
- Le fonctionnement des liens redondants.
- La communication avec le réseau externe simulé.

## 2. Vérification des VLAN

Sur les commutateurs Cisco :

```bash
show vlan brief
```

Cette commande permet de vérifier :
- Les VLAN configurés.
- Les noms des VLAN.
- Les ports associés à chaque VLAN.

## Vérification des VLAN et des trunks

### Vérification des VLAN sur S1

La commande `show vlan brief` permet de vérifier la création et l'état des VLAN sur le commutateur S1.

Les VLAN suivants sont présents et actifs :

- VLAN 10 : EMPLOYES
- VLAN 20 : ADMIN
- VLAN 30 : SERVEURS
- VLAN 40 : INVITES
- VLAN 99 : GESTION
- VLAN 666 : Reserve
- VLAN 999 : NATIF

Les ports inutilisés sont affectés au VLAN 666.

![Vérification des VLAN sur S1](../images/09-vlan-s1.png)



## 3. Vérification des trunks

```bash
show interfaces trunk
```

Permet de vérifier les liens trunk et les VLAN autorisés.

### Vérification des trunks sur S1

La commande `show interfaces trunk` permet de vérifier les liaisons trunk.

Les résultats montrent trois interfaces trunking :

- Po1 : EtherChannel LACP.
- Po2 : EtherChannel PAgP.
- Gig0/1 : liaison trunk vers le routeur.

Le VLAN natif configuré est le VLAN 999. Les VLAN autorisés sont 10, 20, 30, 40 et 99.

![Vérification des trunks sur S1](../images/10-trunks-s1.png)

### Conclusion

Les VLAN sont créés et actifs sur S1. Les trois liaisons trunk sont opérationnelles et utilisent le VLAN natif 999. La liste des VLAN autorisés est documentée pour faciliter la vérification de la configuration.


## 4. Vérification d'EtherChannel

```bash
show etherchannel summary
```

Permet de vérifier l'état des groupes EtherChannel configurés avec LACP ou PAgP.

## Vérification du protocole EtherChannel

La commande `show etherchannel summary` permet de vérifier l'état des agrégations de liens entre les commutateurs.

### Résultat sur S1

S1 possède deux agrégations opérationnelles :
- Po1 : EtherChannel avec LACP.
- Po2 : EtherChannel avec PAgP.

![Vérification EtherChannel sur S1](../images/07-etherchannel-s1.png)

### Résultat sur S2

S2 possède une agrégation opérationnelle :
- Po1 : EtherChannel avec LACP.

![Vérification EtherChannel sur S2](../images/08-etherchannel-s2.png)

### Conclusion

Les résultats confirment que les port-channels sont opérationnels et que les interfaces physiques sont correctement regroupées dans leurs agrégations respectives.

## 5. Vérification de HSRP

Sur R1 et R2 :


```bash
show standby brief

```

Permet de vérifier :
- Le routeur actif (Active).
- Le routeur en attente (Standby).
- Les adresses IP virtuelles.
- Les groupes HSRP.

## Vérification du protocole HSRP

La commande `show standby brief` permet de vérifier l'état des groupes HSRP sur les routeurs R1 et R2.

### Résultat sur R1

R1 est le routeur actif pour les VLAN 10, 30 et 99. Il est en attente (*Standby*) pour les VLAN 20 et 40.

![Vérification HSRP sur R1](../images/05-hsrp-r1.png)

### Résultat sur R2

R2 est le routeur actif pour les VLAN 20 et 40. Il est en attente (*Standby*) pour les VLAN 10, 30 et 99.

![Vérification HSRP sur R2](../images/06-hsrp-r2.png)

### Conclusion

Les résultats confirment que les cinq groupes HSRP sont opérationnels. Les routeurs R1 et R2 assurent la redondance des passerelles conformément au plan de configuration prévu.

## 6. Vérification du routage

Sur les routeurs :

```bash
show ip route
```

Cette commande affiche la table de routage.

Pour vérifier les routes statiques :

```bash
show running-config | include ip route
```

Pour vérifier les routes récapitulatives sur R-FAI :

```bash
show ip route 172.20.8.0
```

## Vérification du routage

La commande `show ip route` permet de consulter la table de routage de chaque routeur et de vérifier les réseaux connus.

### Résultat sur R1

R1 possède les réseaux internes directement connectés ainsi qu'une route statique par défaut vers R-FAI.

![Table de routage de R1](../images/11-routage-r1.png)

### Résultat sur R2

R2 possède également les réseaux internes directement connectés ainsi qu'une route statique par défaut vers R-FAI.

![Table de routage de R2](../images/12-routage-r2.png)

### Résultat sur R-FAI

R-FAI possède une route récapitulative vers le réseau interne `172.20.8.0/22`, ainsi que les réseaux directement connectés représentant les liaisons vers R1, R2 et le réseau externe simulé.

![Table de routage de R-FAI](../images/13-routage-r-fai.png)

### Conclusion

Les tables de routage montrent que les routeurs connaissent leurs réseaux directement connectés et leurs routes statiques principales. La route récapitulative permet à R-FAI de joindre les réseaux internes avec une seule entrée de routage.

## 7. Tests de connectivité

Depuis un poste client :

```bash
ipconfig
```

Vérifier que le poste possède :
- Une adresse IP valide.
- Un masque de sous-réseau correct.
- Une passerelle par défaut correspondant à l'adresse virtuelle HSRP.

Tester ensuite la passerelle :

```bash
ping 172.20.9.254
```

Tester la communication avec un autre équipement du réseau, puis avec l'adresse externe simulée :

```bash
ping 203.0.113.1
```

## Vérification de la connectivité réseau

Cette section présente les tests réalisés pour vérifier la communication entre les postes clients, les passerelles HSRP, les différents VLAN et le réseau externe simulé.

### 1. Vérification de la configuration DHCP

La commande `ipconfig` permet de vérifier les paramètres IPv4 attribués automatiquement aux postes clients.

**PC-A — VLAN 10**

- Adresse IPv4 : `172.20.8.9`
- Masque : `255.255.254.0`
- Passerelle : `172.20.9.254`

![Configuration IP de PC-A](../images/14-ipconfig-pc-a.png)


**PC-B — VLAN 20**

- Adresse IPv4 : `172.20.10.9`
- Masque : `255.255.255.128`
- Passerelle : `172.20.10.126`

![Configuration IP de PC-B](../images/15-ipconfig-pc-b.png)

Les deux postes ont reçu correctement leurs paramètres réseau par DHCP.

### 2. Test de connectivité des passerelles HSRP

Depuis PC-A :

```bash
ping 172.20.9.254
```

![Ping de la passerelle depuis PC-A](../images/16-ping-pc-a-passerelle.png)

Résultat : 4 paquets reçus sur 4, soit 0 % de perte.

Depuis PC-B :

```bash
ping 172.20.10.126
```
![Ping de la passerelle depuis PC-B](../images/17-ping-pc-b-passerelle.png)

Résultat : 4 paquets reçus sur 4, soit 0 % de perte.

Ces tests confirment que les deux postes communiquent avec leurs passerelles virtuelles HSRP.

### 3. Test de connectivité vers le réseau externe

Depuis PC-A :

```bash
ping 203.0.113.1
```

![Ping externe depuis PC-A](../images/18-ping-pc-a-externe.png)

Résultat final : 4 paquets reçus sur 4, soit 0 % de perte.

Depuis PC-B :

```bash
ping 203.0.113.1
```

![Ping externe depuis PC-B](../images/19-ping-pc-b-externe.png)

Résultat : 4 paquets reçus sur 4, soit 0 % de perte.

L'adresse `203.0.113.1` correspond à Loopback0 sur le routeur R-FAI et représente le réseau externe simulé.

### 4. Vérification du chemin réseau avec Tracert

Depuis PC-A :

```bash
tracert 203.0.113.1
```
![Traceroute depuis PC-A](../images/20-tracert-pc-a.png)

Résultat :

- Saut 1 : `172.20.9.253` — R1.
- Saut 2 : `203.0.113.1` — Loopback0 de R-FAI.

Le chemin réseau est complété en deux sauts.

### 5. Test de communication inter-VLAN

Depuis PC-B vers PC-A :

```bash
ping 172.20.10.9
```
![Test de communication inter-VLAN entre PC-B et PC-A](../images/21-ping-inter-vlan.png)

Résultat : 4 paquets reçus sur 4, soit 0 % de perte.

Ce test confirme que les postes situés dans les VLAN 10 et 20 peuvent communiquer entre eux grâce au routage inter-VLAN.

### 6. Tableau récapitulatif des résultats

| Test | Résultat |
|---|---|
| Attribution DHCP PC-A | Réussi |
| Attribution DHCP PC-B | Réussi |
| Ping passerelle PC-A | Réussi |
| Ping passerelle PC-B | Réussi |
| Ping externe depuis PC-A | Réussi |
| Ping externe depuis PC-B | Réussi |
| Tracert depuis PC-A | Réussi |
| Communication inter-VLAN | Réussi |

### Conclusion

Les tests réalisés confirment le bon fonctionnement de l'attribution DHCP, des passerelles HSRP, du routage inter-VLAN et de la communication avec le réseau externe simulé.

Les résultats obtenus démontrent que les postes clients peuvent communiquer avec leurs passerelles, entre différents VLAN et avec le réseau externe.

## 8. Vérification du chemin réseau

```bash
tracert 203.0.113.1
```

![Vérification du chemin réseau depuis PC-A](../images/20-tracert-pc-a.png)

Cette commande permet d'observer les équipements traversés par les paquets jusqu'à la destination.

Sur un routeur Cisco, utiliser :

```bash
traceroute 203.0.113.1
```

## 9. Tests de redondance

Les tests suivants permettent d'évaluer la tolérance aux pannes :

- Vérifier le basculement HSRP en interrompant le routeur actif.
- Vérifier le retour du routeur prioritaire avec la fonction preempt.
- Vérifier le comportement d'EtherChannel lorsqu'un lien membre est interrompu.
- Vérifier la continuité du réseau en cas de panne d'un lien.

**Important :** ces tests doivent être réalisés dans Packet Tracer ou dans un environnement de laboratoire contrôlé.

### Test de basculement HSRP — VLAN 10

Après l'arrêt de l'interface GigabitEthernet0/1.10 sur R1, R2 est automatiquement devenu le routeur actif pour le VLAN 10.

L'adresse IP virtuelle `172.20.9.254` est conservée.

![Basculement HSRP sur R2](../images/22-hsrp-failover-r2.png)

### Retour à l'état normal après le basculement

Après la réactivation de l'interface `GigabitEthernet0/1.10` sur R1, le protocole HSRP a permis à R1 de reprendre automatiquement son rôle de routeur actif grâce à la commande `preempt`.

Sur R2, la commande `show standby brief` confirme que R2 est redevenu le routeur en attente (*Standby*) pour le VLAN 10.

![Retour à l'état normal HSRP sur R2](../images/23-hsrp-retour-normal-r2.png)

**Résultat :** le basculement vers R2 et le retour automatique vers R1 ont été validés.

### Test de panne d'un lien physique — EtherChannel LACP

Une panne a été simulée en désactivant l'interface FastEthernet0/1 sur S1.

Les commandes `show etherchannel summary` exécutées sur S1 et S2 confirment que :

- Le port-channel Po1 reste opérationnel (`SU`).
- Fa0/1 est désactivée (`D`).
- Fa0/2 reste intégrée dans l'agrégation (`P`).

**Résultat :** EtherChannel maintient son fonctionnement malgré la perte d'un des deux liens physiques.

**Vérification sur S1 :**

![EtherChannel après panne sur S1](../images/24-etherchannel-panne-s1.png)

**Vérification sur S2 :**

![EtherChannel après panne sur S2](../images/25-etherchannel-panne-s2.png)

### Retour à l'état normal après le test EtherChannel

Après la réactivation de l'interface FastEthernet0/1 sur S1, la commande `show etherchannel summary` confirme que les deux interfaces physiques sont de nouveau intégrées dans Po1.

- Fa0/1 : intégrée (`P`).
- Fa0/2 : intégrée (`P`).
- Po1 : opérationnel (`SU`).

**Résultat :** l'agrégation EtherChannel LACP a retrouvé son état initial.

![Retour à l'état normal EtherChannel sur S1](../images/26-etherchannel-retour-normal-s1.png)

---
### Test de panne d'un lien physique — EtherChannel PAgP

Une panne a été simulée en désactivant l'interface FastEthernet0/3 sur S1.

Les commandes `show etherchannel summary` exécutées sur S1 et S3 confirment que :

- Le port-channel Po2 reste opérationnel (`SU`).
- Fa0/3 est désactivée (`D`).
- Fa0/4 reste intégrée dans l'agrégation (`P`).

**Résultat :** EtherChannel maintient son fonctionnement malgré la perte d'un des deux liens physiques.

**Vérification sur S1 :**

![EtherChannel après panne sur S1](../images/27-etherchannel-panne-s1.png)

**Vérification sur S3 :**

![EtherChannel après panne sur S3](../images/28-etherchannel-panne-s3.png)

### Retour à l'état normal après le test EtherChannel

Après la réactivation de l'interface FastEthernet0/3 sur S1, la commande `show etherchannel summary` confirme que les deux interfaces physiques sont de nouveau intégrées dans Po2.

- Fa0/3 : intégrée (`P`).
- Fa0/4 : intégrée (`P`).
- Po2 : opérationnel (`SU`).

**Résultat :** l'agrégation EtherChannel PAgP a retrouvé son état initial.

![Retour à l'état normal EtherChannel sur S1](../images/29-etherchannel-retour-normal-s1.png)

---

### Vérification de la connectivité réseau

Pendant que Fa0/3 était désactivée, un test de connectivité a été effectué depuis PC-A vers l'adresse `203.0.113.1`, correspondant à Loopback0 du routeur R-FAI.

Commande exécutée :

```bash
ping 203.0.113.1
```
![Retour à l'état normal EtherChannel sur S1](../images/30-pagp-test-connectivite.png)

Résultat obtenu :

- Paquets envoyés : 4.
- Paquets reçus : 4.
- Paquets perdus : 0.
- Taux de perte : 0 %.


### Conclusion

Le test confirme que la communication avec le réseau externe simulé a été maintenue malgré l'indisponibilité d'un des deux liens physiques de l'EtherChannel PAgP.

Le Port-Channel est resté opérationnel grâce au lien physique restant. Après réactivation de Fa0/3, les deux interfaces ont retrouvé leur état opérationnel.

La continuité de la communication est donc validée dans le scénario de panne testé.

## 10. Résultats des tests

Les résultats réels doivent être consignés après l'exécution des tests.

| Test | Résultat observé |
|---|---|
| Communication entre VLAN | À compléter |
| Attribution DHCP | À compléter |
| Passerelle HSRP | À compléter |
| Routage vers le réseau externe | À compléter |
| Basculement HSRP | À compléter |
| Fonctionnement EtherChannel | À compléter |

### Vérification et validation du protocole HSRP

La commande `show standby brief` a permis de vérifier le fonctionnement du protocole HSRP sur les VLAN 10, 20, 30, 40 et 99.

Les résultats confirment que les routeurs R1 et R2 assurent correctement la redondance des passerelles.

Une anomalie a été détectée sur le sous-interface `GigabitEthernet0/1.99` de R1. L'encapsulation était configurée sur le VLAN natif 999 au lieu du VLAN 99.

Après correction avec `encapsulation dot1Q 99`, les deux routeurs ont retrouvé une communication HSRP normale.

**Résultat :** R1 et R2 occupent les rôles Active et Standby conformément au plan de redondance prévu.

## 11. Conclusion

Les commandes de vérification permettent de contrôler la configuration des équipements et de diagnostiquer les problèmes de connectivité.

Les tests de redondance permettent également de vérifier la capacité du réseau à maintenir ses services lorsqu'un équipement ou un lien devient indisponible.
