# Image de départ : Apache + PHP 8.4 (sert aussi du HTML seul)
FROM php:8.4-apache

# Copie uniquement le contenu du dossier site/ dans le dossier publié par Apache
COPY site/ /var/www/html/

# Documente le port 80 sur lequel Apache écoute
EXPOSE 80
