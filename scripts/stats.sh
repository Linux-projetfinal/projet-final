#!/bin/bash

# Nom du conteneur : premier argument, ou "site" par défaut
CONTENEUR=${1:-site}

# Vérifie que le conteneur existe (sortie et erreurs masquées)
if ! docker inspect "$CONTENEUR" > /dev/null 2>&1; then
    # Explique le problème
    echo "Erreur : le conteneur $CONTENEUR n'existe pas"
    # Quitte avec un code d'erreur
    exit 1
fi

# Lit le journal d'accès HTTP du conteneur (écarte les logs système/démarrage de Nginx)
LOGS=$(docker logs "$CONTENEUR" 2>/dev/null | grep -E '^[0-9a-fA-F.:]+ - ' || true)

# Vérifie que le journal n'est pas vide (-z : chaîne vide)
if [ -z "$LOGS" ]; then
    # Explique le problème
    echo "Erreur : le conteneur $CONTENEUR n'a reçu aucune visite"
    # Quitte avec un code d'erreur
    exit 1
fi

# Compte les requêtes : une ligne de journal par requête
REQUETES=$(echo "$LOGS" | wc -l)

# Compte les erreurs 404 : le champ 9 est le code de réponse
ERREURS=$(echo "$LOGS" | cut -d' ' -f9 | grep -c '^404$' || true)

# Trouve l'IP la plus active : champ 1, comptée, triée, première ligne, puis on garde l'IP
IP=$(echo "$LOGS" | cut -d' ' -f1 | sort | uniq -c | sort -rn | head -1 | awk '{print $2}')

# Trouve la page la plus demandée : champ 7, comptée, triée, première ligne, puis on garde la page
PAGE=$(echo "$LOGS" | cut -d' ' -f7 | sort | uniq -c | sort -rn | head -1 | awk '{print $2}')

# Affiche le nombre de requêtes
echo "Requêtes : $REQUETES"

# Affiche le nombre d'erreurs 404
echo "Erreurs 404 : $ERREURS"

# Affiche l'IP la plus active
echo "IP la plus active : $IP"

# Affiche la page la plus demandée
echo "Page la plus demandée : $PAGE"
