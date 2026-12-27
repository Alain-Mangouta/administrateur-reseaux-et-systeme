# Étape 0 : préparation du laboratoire

**Objectif :** disposer d'un serveur Ubuntu avec une adresse fixe, prêt à recevoir Samba AD.

## 0.1 Créer la machine virtuelle

| Réglage | Valeur |
|---|---|
| Logiciel | VMware Workstation Pro |
| Système | Ubuntu Server 24.04 LTS |
| Nom | `serverdc` |
| Mémoire / processeurs | 8 Go ou plus / 2 |
| Disque | 60 Go |
| Réseau | NAT |

Pendant l'installation, cocher **Install OpenSSH server**.

```bash
sudo apt update && sudo apt upgrade -y
```

Instantané : `01-ubuntu-propre`.


**Capture :** Réglages de la machine virtuelle

![Réglages de la machine virtuelle](../images/00-01-reglages-vm.png)

**Capture :** Mise à jour du système

![Mise à jour du système](../images/00-02-mise-a-jour.png)

## 0.2 Configurer deux cartes réseau

| Carte | Réglage VMware | Rôle | Adresse |
|---|---|---|---|
| 1 ( `eth0`) | NAT | Accès à Internet | Automatique (DHCP) |
| 2 ( `eth1`) | LAN Segment `reseau-interne` | Réseau local des clients | `192.168.10.1/24` (fixe) |

Serveur éteint : **VM → Settings → Add → Network Adapter**, puis **LAN Segments → Add** et choisir `reseau-interne`.

> Les noms `ens33` et `ens37` sont des exemples : les vérifier avec `ip -br a`.

```bash
ip -br a
ls /etc/netplan/
sudo nano /etc/netplan/50-cloud-init.yaml
```

```yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: true
    eth1:
      dhcp4: false
      addresses:
        - 192.168.10.1/24
```

```bash
sudo netplan apply
```


**Capture :** Les deux cartes réseau dans VMware

![Les deux cartes réseau dans VMware](../images/00-03-cartes-reseau.png)

**Capture :** Fichier netplan

![Fichier netplan](../images/00-04-netplan.png)

## 0.3 Accès à distance par SSH

SSH permet de commander le serveur depuis un autre ordinateur.

```bash
sudo apt update
sudo apt install -y ssh
sudo systemctl enable --now ssh
systemctl status ssh
```

Depuis l'ordinateur physique, utiliser l'adresse de la carte NAT (remplacer les valeurs d'exemple) :

```bash
ssh adminlab@172.20.45.38
```

Depuis un client du réseau interne : `ssh adminlab@192.168.10.1`.

**Capture :** Service SSH actif

![Service SSH actif](../images/00-05-ssh-actif.png)

**Capture :** Connexion SSH à distance

![Connexion SSH à distance](../images/00-06-connexion-ssh.png)

## 0.4 Vérifier

| Commande | Résultat attendu |
|---|---|
| `hostname` | `serverdc` |
| `ip -br a` | deux cartes, dont `192.168.10.1` |
| `ip route` | une ligne `default` sur la carte NAT seulement |
| `ping -c 3 ubuntu.com` | des réponses |


Instantané : `02-reseau-ok`.


