#!/bin/bash
set -euo pipefail

# Ce script tourne sur la MACHINE LOCALE du dev.
# Il envoie les fichiers d'orchestration sur la VM de prod via scp, puis s'y
# connecte en SSH pour faire docker login + pull + compose up.

if [ ! -f ".env" ]; then
  echo "Fichier .env manquant. Crée-le à partir de .env.example."
  exit 1
fi

set -a
source .env
set +a

: "${SSH_HOST:?SSH_HOST non défini dans .env}"
: "${SSH_USER:?SSH_USER non défini dans .env}"
SSH_PORT="${SSH_PORT:-22}"
SSH_KEY_PATH="${SSH_KEY_PATH:-$HOME/.ssh/id_ed25519}"
REMOTE_REPO_DIR="${REMOTE_REPO_DIR:-~/ALUMABEN/ALUMABEN}"

# --- Log local : ./logs/prod-deploy-<timestamp>.log ---
mkdir -p logs
LOG_FILE="logs/prod-deploy-$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "$LOG_FILE") 2>&1

echo "=== Déploiement prod du $(date '+%Y-%m-%d %H:%M:%S') ==="
echo "Connexion SSH à ${SSH_USER}@${SSH_HOST}:${SSH_PORT}"
echo "Repo distant   : ${REMOTE_REPO_DIR}"
echo "Log local      : ${LOG_FILE}"
echo ""

# --- Envoi des fichiers de configuration sur la VM ---
echo "Envoi des fichiers de configuration sur la VM..."
ssh -p "$SSH_PORT" -i "$SSH_KEY_PATH" "$SSH_USER@$SSH_HOST" "
  mkdir -p ~/ALUMABEN/nginx
  [ -d ~/ALUMABEN/nginx/nginx.prod.conf ] && rm -rf ~/ALUMABEN/nginx/nginx.prod.conf || true
  [ -d ~/ALUMABEN/nginx/nginx.conf ] && rm -rf ~/ALUMABEN/nginx/nginx.conf || true
"

scp -P "$SSH_PORT" -i "$SSH_KEY_PATH" docker-compose.prod.yml "$SSH_USER@$SSH_HOST:~/ALUMABEN/docker-compose.prod.yml"
scp -P "$SSH_PORT" -i "$SSH_KEY_PATH" nginx/nginx.prod.conf "$SSH_USER@$SSH_HOST:~/ALUMABEN/nginx/nginx.prod.conf"
scp -P "$SSH_PORT" -i "$SSH_KEY_PATH" .env "$SSH_USER@$SSH_HOST:~/ALUMABEN/.env"

echo "Démarrage des conteneurs sur la VM..."
ssh -p "$SSH_PORT" -i "$SSH_KEY_PATH" "$SSH_USER@$SSH_HOST" "
  set -e
  cd ~/ALUMABEN
  set -a
  source .env
  set +a
  
  if [ -n \"\$DOCKERHUB_USERNAME\" ] && [ -n \"\$DOCKERHUB_TOKEN\" ]; then
    echo \"Connexion à Docker Hub sur la VM...\"
    echo \"\$DOCKERHUB_TOKEN\" | docker login -u \"\$DOCKERHUB_USERNAME\" --password-stdin
  fi

  echo \"Pull de l'image \$DOCKER_IMAGE...\"
  docker pull \"\$DOCKER_IMAGE\"
  
  echo \"Démarrage de la stack docker...\"
  docker compose -f docker-compose.prod.yml up -d --force-recreate --renew-anon-volumes
  
  echo \"État des conteneurs :\"
  docker compose -f docker-compose.prod.yml ps
"

echo ""
echo "Déploiement prod terminé. Log : ${LOG_FILE}"
