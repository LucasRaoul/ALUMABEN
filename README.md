# Thème WordPress Alumaben

Un thème WordPress simple avec un changeur de couleur d'arrière-plan interactif.

## Fonctionnalités

- Design propre et minimaliste
- Bouton interactif de changement de couleur d'arrière-plan
- Mise en page responsive
- Construit avec CSS et JavaScript modernes

## Structure du Projet

```
├── Dockerfile                    # Image Docker pour la production
├── docker-compose.dev.yml       # Stack dev (wordpress + db + phpmyadmin, wpcli en profile init)
├── docker-compose.prod.yml      # Stack prod (image proprio + db + phpmyadmin + nginx reverse proxy)
├── nginx/default.conf           # Config reverse proxy nginx (prod uniquement)
├── build-and-push.sh           # Construire et pousser l'image Docker sur DockerHub
├── start-dev.sh                # Démarrer l'environnement de développement
├── start-prod.sh               # Démarrer l'environnement de production
├── .env.example                # Modèle de variables d'environnement
├── wp-content/themes/alumaben/  # Fichiers du thème WordPress (bind-mount en dev, copié dans l'image en prod)
```

## Architecture

### Développement (3 conteneurs + 1 init optionnel)
```
[localhost:DEV_PORT] ──► wordpress ──► db (mariadb)
[localhost:PMA_PORT] ──► phpmyadmin ──► db
wpcli (profile "init") : install WP + activation thème, one-shot
```
Le thème est bind-mounté → modifications visibles en live sans rebuild.

### Production (4 conteneurs : 3 applicatifs + 1 reverse proxy)
```
[VM:PORT]     ──► nginx ──► wordpress ──► db
[VM:PMA_PORT] ──► nginx ──► phpmyadmin ──► db
```
- Le code du thème est **embarqué dans l'image** (pas de bind-mount).
- `db` est sur un network `backend` marqué `internal: true` (pas d'accès Internet).
- Seul `nginx` (proxy) expose des ports sur l'hôte.

## Démarrage Rapide

### Configuration de Développement

1. Cloner le dépôt :
   ```bash
   git clone https://github.com/LucasRaoul/ALUMABEN.git
   cd ALUMABEN
   ```

2. Copier le fichier d'environnement et remplir vos valeurs :
   ```bash
   cp .env.example .env
   # Éditer .env avec vos identifiants de base de données et paramètres
   ```

3. Démarrer l'environnement de développement :
   ```bash (dans un gitbash)
   ./start-dev.sh
   ```

4. Accéder à votre site WordPress :
   - WordPress : http://localhost:8080 (ou votre PORT configuré)
   - phpMyAdmin : http://localhost:8081 (ou votre PMA_PORT configuré)

### Configuration de Production

1. Construire et pousser l'image Docker :
   ```bash
   ./build-and-push.sh votre-nom-utilisateur-dockerhub
   ```

2. Configurer votre environnement de production :
   - Copier `.env.example` vers `.env`
   - Remplir les identifiants de base de données de production
   - Définir `DOCKER_IMAGE` sur votre image poussée (ex. : `votre-nom-utilisateur-dockerhub/alumaben:latest`)

3. Démarrer l'environnement de production :
   ```bash
   ./start-prod.sh
   ```

## Variables d'Environnement

Copiez `.env.example` vers `.env` et configurez les variables suivantes :

### Configuration de Base de Données
- `MYSQL_DATABASE` : Nom de la base de données
- `MYSQL_USER` : Utilisateur de la base de données
- `MYSQL_PASSWORD` : Mot de passe de la base de données
- `MYSQL_ROOT_PASSWORD` : Mot de passe root

### Configuration WordPress
- `WORDPRESS_DB_HOST` : Hôte de la base de données (par défaut : db)
- `WORDPRESS_DB_NAME` : Nom de la base de données WordPress
- `WORDPRESS_DB_USER` : Utilisateur de la base de données WordPress
- `WORDPRESS_DB_PASSWORD` : Mot de passe de la base de données WordPress

### Ports
- `DEV_PORT` : Port WordPress en dev (par défaut : 8080)
- `PORT` : Port WordPress en prod via le reverse proxy (par défaut : 80)
- `PMA_PORT` : Port phpMyAdmin (par défaut : 8081)

### Production
- `DOCKER_IMAGE` : Image propriétaire à utiliser (ex. `votre-user/alumaben:latest`)

### Configuration WordPress (Optionnel)
- `WP_URL` : URL du site WordPress
- `WP_TITLE` : Titre du site
- `WP_ADMIN_USER` : Nom d'utilisateur administrateur
- `WP_ADMIN_PASSWORD` : Mot de passe administrateur
- `WP_ADMIN_EMAIL` : Email administrateur

## Développement

### Développement du Thème

Les fichiers du thème sont situés dans `wp-content/themes/alumaben/` :

- `style.css` : Feuille de style principale avec les informations du thème et les styles
- `index.php` : Fichier modèle principal avec la fonctionnalité de changement d'arrière-plan
- `functions.php` : Fonctions du thème pour mettre en file d'attente les styles

### Effectuer des Modifications

En mode développement, les fichiers du thème sont montés en volumes, donc les changements sont reflétés immédiatement sans reconstruire le conteneur.

### Construction pour la Production

Lorsqu'il est prêt pour la production :

1. Effectuez vos modifications sur le thème
2. Construisez et poussez l'image Docker :
   ```bash
   ./build-and-push.sh votre-nom-utilisateur-dockerhub
   ```
3. Mettez à jour votre `.env` de production avec la nouvelle image
4. Déployez en utilisant `./start-prod.sh`

## Services

### Environnement de Développement
- **WordPress** : WordPress le plus récent avec thème personnalisé
- **MariaDB** : Serveur de base de données
- **phpMyAdmin** : Interface de gestion de base de données
- **WP-CLI** : Interface de ligne de commande WordPress

### Environnement de Production
- **WordPress** : Image Docker personnalisée avec thème intégré (DockerHub)
- **MariaDB** : Serveur de base de données (network interne, non exposé)
- **phpMyAdmin** : Interface de gestion de base de données (derrière le reverse proxy)
- **Nginx** : Reverse proxy — seul service exposé sur l'hôte (ports `PORT` et `PMA_PORT`)

## Prérequis

- Docker et Docker Compose
- Shell Bash (pour exécuter les scripts)
- Compte Docker Hub (pour le déploiement en production)

## Licence

Ce projet est open source. Veuillez vérifier les licences individuelles des composants.