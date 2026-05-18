#!/bin/bash
set -euo pipefail

# Ce script tourne SUR la VM de production.
# Le déploiement à distance (depuis local ou GitHub Actions) est géré par .github/workflows/deploy.yml.

if [ ! -f ".env" ]; then
  echo "Fichier .env manquant. Crée-le à partir de .env.example."
  exit 1
fi

set -a
source .env
set +a

: "${DOCKER_IMAGE:?DOCKER_IMAGE non défini dans .env}"
: "${PORT:?PORT non défini dans .env}"
: "${PMA_PORT:?PMA_PORT non défini dans .env}"

echo "Pull de l'image propriétaire : $DOCKER_IMAGE"
docker pull "$DOCKER_IMAGE"

echo "Démarrage de la stack production..."
docker compose -f docker-compose.prod.yml up -d

echo ""
echo "Stack prod démarrée :"
echo "  WordPress  → http://<IP_VM>:${PORT}"
echo "  phpMyAdmin → http://<IP_VM>:${PMA_PORT}"
