#!/bin/bash

# Arrête le script dès qu'une commande échoue
set -e

# Se place à la racine du dépôt (le dossier parent de scripts/)
cd "$(dirname "$0")/.."

# Récupère les dernières modifications depuis GitHub
git pull

# Reconstruit l'image Docker à partir du Dockerfile
docker build -t projet-final .

# Supprime l'ancien conteneur site (sans erreur s'il n'existe pas)
docker rm -f site 2>/dev/null || true

# Lance le nouveau conteneur : port 8081 de la machine vers le port 80 du conteneur
docker run -d --name site -p 8081:80 projet-final

# Laisse deux secondes à Nginx pour démarrer
sleep 2

# Vérifie que le site répond (-s : silencieux, -f : échec si code HTTP d'erreur)
if curl -sf http://localhost:8081 > /dev/null; then
    # Affiche le message de succès
    echo "Déploiement réussi"
else
    # Affiche le message d'échec
    echo "Échec du déploiement : le site ne répond pas sur le port 8081"
    # Quitte avec un code d'erreur
    exit 1
fi
