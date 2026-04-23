#!/bin/bash
set -e

# --- Chargement des variables ---
if [ ! -f ".env" ]; then
  echo "Erreur : fichier .env introuvable."
  exit 1
fi
source .env

# --- Vérification des credentials ---
if [ -z "$DOCKERHUB_USERNAME" ] || [ -z "$DOCKERHUB_TOKEN" ]; then
  echo "Erreur : DOCKERHUB_USERNAME et DOCKERHUB_TOKEN doivent être définis dans .env"
  exit 1
fi

IMAGE="$DOCKERHUB_USERNAME/alumaben:latest"

# --- Login Docker Hub ---
echo "Connexion à Docker Hub..."
echo "$DOCKERHUB_TOKEN" | docker login -u "$DOCKERHUB_USERNAME" --password-stdin

# --- Build ---
echo "Build de l'image $IMAGE..."
docker build -t "$IMAGE" .

# --- Push ---
echo "Push vers Docker Hub..."
docker push "$IMAGE"

echo ""
echo "Image publiée : $IMAGE"
