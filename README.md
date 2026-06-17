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
├── nginx/nginx.conf             # Config reverse proxy nginx (dev)
├── nginx/nginx.prod.conf        # Config reverse proxy nginx (prod, utilise ${DOMAIN})
├── deploy-dockhub.sh           # Construire et pousser l'image Docker sur DockerHub
├── start-dev.sh                # Démarrer l'environnement de développement
├── start-prod.sh               # Démarrer l'environnement de production
├── .env.example                # Modèle de variables d'environnement
├── wp-content/themes/alumaben/  # Fichiers du thème WordPress (bind-mount en dev, copié dans l'image en prod)
```

## Architecture

### Développement (4 conteneurs)
```
[wp.localhost]  ──► reverseproxy (Nginx) ──► wordpress ──► db (mariadb)
[pma.localhost] ──► reverseproxy (Nginx) ──► phpmyadmin ──► db
wpcli (profile "init") : install WP + activation thème (one-shot, backend)
```
En dev, **seul le dossier du thème** `wp-content/themes/alumaben` est bind-mounté → les modifs du thème sont visibles en live (rafraîchir le navigateur), sans rebuild ni redémarrage. Le reste de WordPress vit dans le volume `wp_html`.

### Production (4 conteneurs)
```
[wp.DOMAIN]  ──► reverseproxy (Nginx) ──► wordpress ──► db (mariadb)
[pma.DOMAIN] ──► reverseproxy (Nginx) ──► phpmyadmin ──► db
```
- Le code du thème est **embarqué dans l'image** (`COPY` dans le `Dockerfile`, pas de bind-mount). Une modif du thème nécessite donc de rebuild **et publier** l'image.
- Le compose de prod **ne build pas** : il consomme une image déjà publiée via `${DOCKER_IMAGE}`.
- L'image de prod est **épinglée** (`wordpress:6.7-php8.3-apache`), alors que le dev utilise `wordpress:latest` — dev et prod ne tournent pas forcément sur les mêmes versions WordPress/PHP.
- `db` est sur un network `backend` marqué `internal: true` (totalement isolé).
- Seul `reverseproxy` (Nginx) expose le port `80` sur l'hôte.

## Démarrage Rapide

### Configuration de Développement

1. Cloner le dépôt :
   ```bash
   git clone https://github.com/LucasRaoul/ALUMABEN.git
   cd ALUMABEN
   ```

2. Rendre tous les scripts exécutables :
   ```bash
   chmod +x *.sh
   ```

3. Copier le fichier d'environnement et remplir vos valeurs :
   ```bash
   cp .env.example .env
   # Éditer .env avec vos identifiants de base de données et paramètres
   ```

4. Démarrer l'environnement de développement :
   ```bash
   ./start-dev.sh
   ```

5. Accéder à votre site WordPress :
   - WordPress : http://wp.localhost:83
   - phpMyAdmin : http://pma.localhost:83

### Configuration de Production (VM VirtualBox Debian)

Cette configuration permet de déployer l'application sur une VM de production **sans cloner de dépôt Git ni stocker de code source sur la VM**.

#### 1. Préparation de la VM Debian (Une seule fois)

1. **Installer Docker & Docker Compose** sur votre VM Debian :
   Connectez-vous en SSH à la VM et exécutez les commandes d'installation officielles :
   ```bash
   sudo apt-get update
   sudo apt-get install -y ca-certificates curl gnupg
   sudo install -m 0755 -d /etc/apt/keyrings
   curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
   sudo chmod a+r /etc/apt/keyrings/docker.gpg
   echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
   sudo apt-get update
   sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
   ```

2. **Autoriser votre utilisateur à lancer Docker sans sudo** (Requis pour le script automatisé) :
   ```bash
   sudo usermod -aG docker $USER
   ```
   *Fermez votre session SSH et reconnectez-vous pour que les changements prennent effet.*

3. **Configurer le Réseau NAT et la Redirection de Ports (Port Forwarding)** dans VirtualBox :
   Puisque la VM utilise par défaut le mode d'accès réseau **NAT**, elle est masquée derrière un sous-réseau virtuel privé et n'est pas accessible directement depuis l'hôte. Pour permettre à votre script de déploiement et à votre navigateur de communiquer avec la VM, vous devez configurer deux règles de redirection :
   - **Étape A** : Dans VirtualBox, sélectionnez votre VM Debian, puis cliquez sur **Settings** (engrenage orange).
   - **Étape B** : Allez dans le menu **Network** (à gauche).
   - **Étape C** : Sur l'**Adapter 1**, assurez-vous que la case **Enable network adapter** est cochée et que le mode d'accès est bien configuré sur **NAT**.
   - **Étape D** : Cliquez sur le menu déroulant **Advanced** pour afficher plus d'options, puis cliquez sur le bouton **Port Forwarding**.
   - **Étape E** : Ajoutez les deux règles suivantes en cliquant sur l'icône verte **`+`** (Ajouter une nouvelle règle) à droite :
     *   **Règle SSH** (pour envoyer la configuration et contrôler la VM) :
         *   *Nom* : `SSH`
         *   *Protocole* : `TCP`
         *   *IP hôte* : `127.0.0.1`
         *   *Port hôte* : `2222` *(ou `2223` en cas de conflit)*
         *   *IP invité* : *(laisser vide)*
         *   *Port invité* : `22` *(le port SSH standard de Debian)*
     *   **Règle HTTP** (pour accéder à WordPress et phpMyAdmin depuis votre navigateur) :
         *   *Nom* : `HTTP`
         *   *Protocole* : `TCP`
         *   *IP hôte* : `127.0.0.1`
         *   *Port hôte* : `80` *(ou `8080` si le port 80 est déjà occupé sur votre machine physique)*
         *   *IP invité* : *(laisser vide)*
         *   *Port invité* : `80` *(le port exposé par le reverse-proxy Nginx)*

4. **[Astuce] Activer la connexion SSH sans mot de passe** (Évite d'écrire son mot de passe 4 fois de suite) :
   Exécutez cette commande depuis le terminal de votre **machine locale** (hôte) :
   ```bash
   ssh-copy-id -p 2222 alumaben@127.0.0.1
   ```

#### 2. Déploiement de l'Application depuis votre Hôte

1. **Remplir le fichier `.env`** localement sur votre machine avec les credentials Docker Hub et SSH :
   ```ini
   DOCKERHUB_USERNAME=votre-compte
   DOCKERHUB_TOKEN=votre-token-pat
   SSH_HOST=127.0.0.1
   SSH_PORT=2222
   SSH_USER=alumaben
   DOMAIN=127.0.0.1.nip.io
   DOCKER_IMAGE=votre-compte/alumaben:latest
   ```
   *Note : `nip.io` est un résolveur DNS générique gratuit qui redirige n'importe quel sous-domaine contenant une IP (ex: `wp.127.0.0.1.nip.io`) directement vers cette IP, permettant de tester le routage multi-domaine de Nginx sans modifier les fichiers hosts.*

2. **Construire et pousser l'image propriétaire** sur Docker Hub :
   ```bash
   ./deploy-dockhub.sh
   ```

3. **Lancer le déploiement automatisé** :
   ```bash
   ./start-prod.sh
   ```
   *Ce script va créer le dossier sur la VM, envoyer uniquement les fichiers d'orchestration (.env, docker-compose.prod.yml, nginx.prod.conf) via scp, connecter la VM à votre compte Docker Hub pour récupérer l'image privée et lancer la stack automatiquement.*

4. **Accéder à l'application** :
   - WordPress : `http://wp.127.0.0.1.nip.io`
   - phpMyAdmin : `http://pma.127.0.0.1.nip.io`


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

### Nginx Reverse Proxy
- `DOMAIN` : Le domaine de base utilisé pour le routage (ex. `localhost` en dev, `<VM_IP>.nip.io` ou `votre-domaine.com` en prod)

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

- `style.css` : Métadonnées du thème (obligatoire pour que WordPress reconnaisse le thème)
- `front-page.php` : Template de la page d'accueil — logo, color picker interactif, palettes
- `index.php` : Fichier modèle principal avec la fonctionnalité de changement d'arrière-plan
- `functions.php` : Fonctions du thème pour mettre en file d'attente les styles

### Effectuer des Modifications

En mode développement, les fichiers du thème sont montés en volumes, donc les changements sont reflétés immédiatement sans reconstruire le conteneur.

### Construction pour la Production

Lorsqu'il est prêt pour la production :

1. Effectuez vos modifications sur le thème
2. Renseignez `DOCKERHUB_USERNAME` et `DOCKERHUB_TOKEN` dans `.env`
3. Construisez et poussez l'image Docker :
   ```bash
   ./deploy-dockhub.sh
   ```
   *Le script lit les credentials depuis `.env` et publie `$DOCKERHUB_USERNAME/alumaben:latest`.*
4. Vérifiez que `DOCKER_IMAGE` dans `.env` pointe sur l'image publiée
5. Déployez en utilisant `./start-prod.sh`

## Services

### Environnement de Développement
- **WordPress** : `wordpress:latest` (thème en bind-mount)
- **MariaDB** : Serveur de base de données
- **phpMyAdmin** : Interface de gestion de base de données
- **WP-CLI** : Interface de ligne de commande WordPress

### Environnement de Production
- **WordPress** : image Docker personnalisée basée sur `wordpress:6.7-php8.3-apache`, thème intégré (`COPY`), publiée sur DockerHub
- **MariaDB** : Serveur de base de données (network `backend` interne, non exposé)
- **phpMyAdmin** : Interface de gestion de base de données (derrière le reverse proxy)
- **Nginx** : Reverse proxy — seul service exposé sur l'hôte (port `80`), route les requêtes HTTP selon les domaines `wp.${DOMAIN}` et `pma.${DOMAIN}`.

## Prérequis

- Docker et Docker Compose
- Shell Bash (pour exécuter les scripts)
- Compte Docker Hub (pour le déploiement en production)

## Licence

Ce projet est open source. Veuillez vérifier les licences individuelles des composants.