#!/bin/bash
set -e

if [ ! -f ".env" ]; then
  echo "Fichier .env manquant. Crée-le avec les variables de production."
  exit 1
fi

source .env

docker pull "$DOCKER_IMAGE"
docker compose -f docker-compose.prod.yml up -d

echo "Stack prod démarrée :"
echo "  WordPress  → http://localhost:${PORT}"
echo "  phpMyAdmin → http://localhost:${PMA_PORT}"
