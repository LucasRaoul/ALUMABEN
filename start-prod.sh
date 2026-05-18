#!/bin/bash
set -euo pipefail

# Tourne sur la machine LOCALE du dev.
# Se connecte en SSH à la VM de prod, pull la nouvelle image Docker et redémarre la stack.
# Aucun git pull : les fichiers de conf (compose, nginx, .env) sont déjà sur la VM.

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

echo "=== Déploiement prod du $(date '+%Y-%m-%d %H:%M:%S') ==="
echo "Connexion SSH à ${SSH_USER}@${SSH_HOST}:${SSH_PORT}"
echo "Repo distant   : ${REMOTE_REPO_DIR}"
echo ""

ssh -p "$SSH_PORT" -i "$SSH_KEY_PATH" "$SSH_USER@$SSH_HOST" "
  set -e
  cd $REMOTE_REPO_DIR
  docker compose -f docker-compose.prod.yml pull wordpress
  docker compose -f docker-compose.prod.yml up -d
  docker compose -f docker-compose.prod.yml ps
"

echo ""
echo "Déploiement prod terminé."
