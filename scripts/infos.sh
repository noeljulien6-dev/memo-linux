#!/bin/bash
# Script d'exemple : variables + commande date
# Utilisation : chmod +x infos.sh puis ./infos.sh [nom]

# Variables (PAS d'espace autour du =)
NOM="${1:-$USER}"                 # 1er argument, sinon l'utilisateur connecté
JOUR=$(date +%d/%m/%Y)            # $( ) récupère le résultat d'une commande
HEURE=$(date +%H:%M:%S)
JOUR_SEMAINE=$(date +%A)
FICHIER="sauvegarde_$(date +%Y-%m-%d_%H-%M).tar.gz"

echo "Bonjour $NOM"
echo "Nous sommes $JOUR_SEMAINE $JOUR, il est $HEURE"
echo "Machine : $(hostname) - IP : $(hostname -I)"

# Sauvegarde du site web avec la date dans le nom
tar -czf "$HOME/$FICHIER" /var/www/html 2>/dev/null
echo "Sauvegarde créée : $HOME/$FICHIER"
