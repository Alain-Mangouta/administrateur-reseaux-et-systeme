#!/bin/bash
# Crée les utilisateurs et les groupes Samba AD à partir d'un fichier CSV.
# Format du CSV : login;motdepasse;departement
# Utilisation   : sudo ./creer_utilisateurs.sh utilisateurs.csv

fichier="${1:-utilisateurs.csv}"

if [[ ! -r "$fichier" ]]; then
    echo "Erreur : fichier '$fichier' introuvable." >&2
    exit 1
fi

erreurs=0

# Le fichier est lu sur le canal 3, sans sa ligne de titres.
# tr retire les retours à la ligne ajoutés par Windows.
while IFS=';' read -r -u 3 login motdepasse departement || [[ -n "$login" ]]
do
    [[ -z "$login" ]] && continue          # ligne vide : on passe

    if [[ -z "$motdepasse" || -z "$departement" ]]; then
        echo "Ligne incomplète pour '$login' : ignorée." >&2
        erreurs=$((erreurs + 1))
        continue
    fi

    if [[ "$motdepasse" == "A_REMPLACER" ]]; then
        echo "Mot de passe non remplacé pour '$login' : ignoré." >&2
        erreurs=$((erreurs + 1))
        continue
    fi

    echo "Traitement de : $login"

    # 1. Créer l'utilisateur s'il n'existe pas
    if samba-tool user list | grep -qxF -- "$login"; then
        echo "  utilisateur déjà présent"
    elif ! samba-tool user create "$login" "$motdepasse"; then
        erreurs=$((erreurs + 1))
        continue
    fi

    # 2. Créer le groupe du département s'il n'existe pas
    if ! samba-tool group list | grep -qxF -- "$departement"; then
        samba-tool group add "$departement" || { erreurs=$((erreurs + 1)); continue; }
    fi

    # 3. Ajouter l'utilisateur au groupe
    samba-tool group addmembers "$departement" "$login" || erreurs=$((erreurs + 1))
done 3< <(tail -n +2 "$fichier" | tr -d '\r')

echo "Terminé. Nombre d'erreurs : $erreurs"
[[ $erreurs -eq 0 ]]
