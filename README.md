# Descente en eaux profondes

## Présentation du projet

**Descente en eaux profondes** est un site web statique interactif consacré aux différentes zones océaniques, de la surface jusqu'aux abysses :

* **Zone ensoleillée (0 à 200 m)** : poisson-clown, tortue verte, requin-baleine
* **Zone crépusculaire (200 à 1 000 m)** : calmar géant, cachalot
* **Zone abyssale (plus de 1 000 m)** : baudroie abyssale, crabe des profondeurs

Le site inclut un tableau de bord affichant la profondeur et la pression estimée au défilement, un mode lampe de sous-marin qui suit le curseur, des fiches d'observation dépliables et un mini-quiz interactif. Il est servi par **Nginx** (`nginx:alpine`) dans un conteneur **Docker**.

### Structure du dépôt

```text
.
├── Dockerfile           # Image Nginx servant le dossier site/
├── .dockerignore        # Fichiers exclus du contexte de build Docker
├── .gitattributes       # Force les fins de ligne LF sur *.sh et Dockerfile
├── README.md            # Documentation du projet
├── scripts/
│   ├── deploy.sh        # Déploiement et vérification du conteneur
│   └── stats.sh         # Statistiques d'accès HTTP du conteneur
└── site/
    ├── index.html       # Page principale et logique interactive (JS)
    └── index.css        # Styles et animations
```

---

## Installation sur un serveur neuf

### Prérequis

Installer `git`, `docker` et `curl` sur le serveur Linux (exemple sous Debian/Ubuntu) :

```bash
sudo apt update
sudo apt install -y git docker.io curl
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"
```

*(Reconnectez-vous à votre session après `usermod` pour utiliser Docker sans `sudo`.)*

### 1. Cloner le dépôt

```bash
git clone https://github.com/Linux-projetfinal/projet-final.git
cd projet-final
```

### 2. Configurer un domaine local

Pour accéder au site via un nom de domaine local (ex. `descente.local`), ajoutez une entrée dans `/etc/hosts` sur la machine cliente ou le serveur :

```bash
echo "127.0.0.1 descente.local" | sudo tee -a /etc/hosts
```

Le site est ensuite accessible sur `http://descente.local:8081`.

*(Optionnel)* Pour y accéder directement sur le port `80` (`http://descente.local`) via un reverse proxy Nginx sur le serveur hôte, créez `/etc/nginx/sites-available/descente.local` :

```nginx
server {
    listen 80;
    server_name descente.local;

    location / {
        proxy_pass http://127.0.0.1:8081;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

Puis activez la configuration :

```bash
sudo ln -s /etc/nginx/sites-available/descente.local /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
```

### 3. Premier déploiement

Rendez les scripts exécutables si nécessaire et lancez le déploiement :

```bash
chmod +x scripts/deploy.sh scripts/stats.sh
./scripts/deploy.sh
```

Vérifiez que le site répond :

```bash
curl -I http://descente.local:8081
```

---

## Scripts

### `scripts/deploy.sh`

Automatise la mise en ligne du site :

1. Se place à la racine du dépôt.
2. Récupère les dernières modifications depuis GitHub (`git pull`).
3. Construit l'image Docker `projet-final` à partir du `Dockerfile`.
4. Supprime l'ancien conteneur `site` s'il existe.
5. Démarre un nouveau conteneur `site` en mappant le port `8081` de l'hôte vers le port `80` de Nginx.
6. Attend 2 secondes puis vérifie avec `curl` que `http://localhost:8081` répond sans erreur HTTP.

Utilisation :

```bash
./scripts/deploy.sh
```

![Déploiement avec deploy.sh et vérification docker ps](docs/Capture%20d%27%C3%A9cran%202026-12-17%20212117.png)

Vérification HTTP sur le port `8081` :

![Vérification curl sur http://localhost:8081](docs/Capture%20d%27%C3%A9cran%202026-12-17%20212303.png)

### `scripts/stats.sh`

Analyse les journaux d'accès HTTP du conteneur Nginx (prend le nom du conteneur en argument, ou `site` par défaut) :

1. Vérifie que le conteneur existe (`docker inspect`).
2. Filtre les lignes de requêtes HTTP dans `docker logs`.
3. Affiche :
   * le nombre total de requêtes ;
   * le nombre d'erreurs `404` ;
   * l'adresse IP la plus active ;
   * la page la plus demandée.

Utilisation :

```bash
./scripts/stats.sh        # Analyse le conteneur "site"
./scripts/stats.sh mon_conteneur
```

![Exemple de sortie du script stats.sh](docs/image.png)

---

## Qui a fait quoi

D'après l'historique Git du dépôt :

* **Azuz-blip** : initialisation du dépôt, développement du site ([`site/index.html`](site/index.html) et [`site/index.css`](site/index.css)), configuration Docker ([`Dockerfile`](Dockerfile), [`.dockerignore`](.dockerignore), [`.gitattributes`](.gitattributes)), écriture des scripts [`scripts/deploy.sh`](scripts/deploy.sh) et [`scripts/stats.sh`](scripts/stats.sh), et documentation.
* **Abdoulaye-Niang0788** : co-réalisation sur la structure du dépôt, le `.dockerignore`, les scripts de déploiement et de statistiques, l'intégration finale du site (PRs `#9` à `#16`), ainsi que la synchronisation de branches (`Merge branch 'main' into feat/anes`).
