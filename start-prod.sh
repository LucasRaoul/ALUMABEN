#!/bin/bash
set -e

# --- Chargement des variables ---
if [ ! -f ".env" ]; then
  echo "Erreur : fichier .env introuvable."
  exit 1
fi
source .env

# --- Vérification des variables requises ---
for VAR in SSH_HOST SSH_PORT SSH_USER SSH_KEY_PATH DOCKERHUB_USERNAME DOCKERHUB_TOKEN; do
  if [ -z "${!VAR}" ]; then
    echo "Erreur : $VAR n'est pas défini dans .env"
    exit 1
  fi
done

echo "Connexion SSH à $SSH_USER@$SSH_HOST..."

ssh -i "$SSH_KEY_PATH" -p "$SSH_PORT" -o StrictHostKeyChecking=no \
  "$SSH_USER@$SSH_HOST" "bash -s" << ENDSSH
set -e

echo "Connexion à Docker Hub..."
echo "$DOCKERHUB_TOKEN" | docker login -u "$DOCKERHUB_USERNAME" --password-stdin

echo "Récupération de l'image..."
docker pull "$DOCKERHUB_USERNAME/alumaben:latest"

echo "Redémarrage de l'application..."
cd ~/ALUMABEN
docker compose -f docker-compose.prod.yml down
docker compose -f docker-compose.prod.yml up -d

echo "Déploiement terminé ✓"
ENDSSH
