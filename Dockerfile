# 1. Partir de l'image légère officielle de Nginx
FROM nginx:alpine

# 2. Copier les fichiers du site dans le dossier web de Nginx
COPY site/ /usr/share/nginx/html
