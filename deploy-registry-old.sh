#!/bin/bash
set -e

# --- Chargement des variables ---
if [ ! -f ".env" ]; then
  echo "Erreur : fichier .env introuvable."
  exit 1
fi
source .env

# --- Récupération de la version depuis le tag git de HEAD ---
# S'il n'y a pas de tag, on utilise le hash court du commit Git.
if ! VERSION=$(git describe --tags --exact-match HEAD 2>/dev/null); then
  VERSION=$(git rev-parse --short HEAD 2>/dev/null || echo "dev")
  echo "Warning: HEAD is not on a git tag. Using commit hash: $VERSION"
fi

REGISTRY="localhost:5000"
USER="alumaben"
IMAGE_NAME="alumaben"
REPO="$REGISTRY/$USER/$IMAGE_NAME"
IMAGE_VERSION="$REPO:$VERSION"
IMAGE_LATEST="$REPO:latest"

echo "Build de l'image $IMAGE_VERSION (alias $IMAGE_LATEST)..."
docker build -t "$IMAGE_VERSION" -t "$IMAGE_LATEST" .

echo "Push vers le registre local ($REGISTRY)..."
docker push "$IMAGE_VERSION"
docker push "$IMAGE_LATEST"

echo ""
echo "Images publiées dans le registre local :"
echo "  $IMAGE_VERSION"
echo "  $IMAGE_LATEST"
