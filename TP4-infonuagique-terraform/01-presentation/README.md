# 01 – Présentation du TP4

## Titre
Infonuagique avec Terraform

## Auteurs
- Alain Mangouta

## Description
Ce travail pratique porte sur l’utilisation de Terraform
pour décrire et gérer des ressources informatiques.

## Objectifs
- Comprendre les principes de l’infonuagique.
- Découvrir la structure d’un projet Terraform.
- Organiser les fichiers du projet.
- Documenter les résultats du TP.

## Fichiers du projet
- `main.tf`
- `provider.tf`
- `variables.tf`
- `Outputs.tf`

## Ressources déclarées dans le TP4

Le projet utilise Terraform pour décrire une infrastructure
Microsoft Azure.

| Ressource | Quantité |
|-----------|----------|
| Groupe de ressources | 1 |
| Réseaux virtuels (VNet) | 2 |
| Sous-réseaux | 4 |
| Connexions entre réseaux (peering) | 2 |
| Table de routage | 1 |
| Routes | 3 |
| Associations de tables de routage | 4 |
| Interface réseau | 1 |
| Machine virtuelle Windows | 1 |
| Groupe de sécurité réseau | 1 |
| Association du groupe de sécurité | 1 |
| Zone DNS privée | 1 |
| Liens DNS avec les réseaux virtuels | 2 |

## Validation

Les captures du déploiement sont présentées dans
[Tests et validation](../07-tests-et-validation/README.md).

## Environnement
- Terraform
- GitHub
