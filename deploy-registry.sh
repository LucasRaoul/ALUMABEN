#!/bin/bash
set -e

# --- Chargement des variables ---
if [ ! -f ".env" ]; then
  echo "Erreur : fichier .env introuvable."
  exit 1
fi
source .env

# --- Vérification des credentials ---
if [ -z "$REGISTRY_USERNAME" ] || [ -z "$REGISTRY_PASSWORD" ]; then
  echo "Erreur : REGISTRY_USERNAME et REGISTRY_PASSWORD doivent être définis dans .env"
  exit 1
fi

# --- Récupération de la version depuis le tag git de HEAD ---
# S'il n'y a pas de tag, on utilise le hash court du commit Git.
if ! VERSION=$(git describe --tags --exact-match HEAD 2>/dev/null); then
  VERSION=$(git rev-parse --short HEAD 2>/dev/null || echo "dev")
  echo "Warning: HEAD is not on a git tag. Using commit hash: $VERSION"
fi

REGISTRY="reg.example.com"
PROJECT="alumaben"
IMAGE_NAME="alumaben"
REPO="$REGISTRY/$PROJECT/$IMAGE_NAME"
IMAGE_VERSION="$REPO:$VERSION"
IMAGE_LATEST="$REPO:latest"

# --- Login Registry ---
echo "Connexion à Registry ($REGISTRY)..."
echo "$REGISTRY_PASSWORD" | docker login -u "$REGISTRY_USERNAME" "$REGISTRY" --password-stdin

# --- Build avec les deux tags (immuable + mouvant) ---
echo "Build de l'image $IMAGE_VERSION (alias $IMAGE_LATEST)..."
docker build -t "$IMAGE_VERSION" -t "$IMAGE_LATEST" .

# --- Push des deux tags ---
echo "Push vers Registry..."
docker push "$IMAGE_VERSION"
docker push "$IMAGE_LATEST"

echo ""
echo "Images publiées :"
echo "  $IMAGE_VERSION"
echo "  $IMAGE_LATEST"
