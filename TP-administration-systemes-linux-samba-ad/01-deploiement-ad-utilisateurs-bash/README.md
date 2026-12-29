# 01 : création des utilisateurs avec Bash et CSV

**Objectif :** créer les comptes de l'entreprise fictive Québec consulting international et les placer dans le groupe de leur département.

| Fichier | Rôle |
|---|---|
| `creer_utilisateurs.sh` | Script de création |
| `utilisateurs.exemple.csv` | Modèle de données, sans vrais mots de passe |
| `utilisateurs.csv` | Copie locale avec les mots de passe, **jamais publiée** |

## Utilisation

```bash
cp utilisateurs.exemple.csv utilisateurs.csv
chmod 600 utilisateurs.csv
nano utilisateurs.csv          # remplacer chaque A_REMPLACER
chmod +x creer_utilisateurs.sh
sudo ./creer_utilisateurs.sh utilisateurs.csv
```

![Exécution du script](../images/01-01-script.png)

## Vérification

```bash
sudo samba-tool user list
sudo samba-tool group list
sudo samba-tool group listmembers Direction
```

![Utilisateurs](../images/01-02-utilisateurs.png)

![Groupes](../images/01-03-groupes.png)

Le test de connexion depuis Windows sera fait après l'intégration du client au domaine.

#  intégration des clients

## Joindre le client Windows 11 au domaine

**Objectif :** permettre à un utilisateur du domaine `serveur2.lan` de se connecter depuis Windows.

| Élément | Valeur |
|---|---|
| Édition | Windows 11 Pro ou Entreprise |
| Nom du poste | `clientwin` |
| Commutateur Hyper-V | Privé `reseau-interne` |
| Adresse | `192.168.10.11/24` |
| DNS | `192.168.10.1` |

Dans PowerShell **en administrateur**, sur le client (adapter le nom de la carte) :

```powershell
Get-NetAdapter
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.10.11 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.10.1
ping 192.168.10.1
nslookup serveur2.lan
```

![Réseau du client](../images/05-01-reseau-client.png)

```powershell
Add-Computer -DomainName serveur2.lan -NewName clientwin -Credential SERVEUR2\Administrator -Restart
```

![Jonction au domaine](../images/05-02-jonction.png)

Après le redémarrage, choisir **Autre utilisateur** et se connecter avec `SERVEUR2\christian_chef`.

```powershell
whoami
whoami /groups
```

![Connexion d'un utilisateur du domaine](../images/05-03-connexion.png)

Sur le serveur :

```bash
sudo samba-tool computer list
```

![Ordinateurs du domaine](../images/05-04-ordinateurs.png)


