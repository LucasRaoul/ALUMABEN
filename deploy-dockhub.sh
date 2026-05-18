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

# --- Récupération de la version depuis le tag git de HEAD ---
# On exige que le commit actuel soit exactement sur un tag git (semver).
# Ça force une décision explicite de release à chaque déploiement.
if ! VERSION=$(git describe --tags --exact-match HEAD 2>/dev/null); then
  echo "Erreur : le commit actuel (HEAD) n'est pas sur un tag git."
  echo "Crée un tag semver avant de déployer :"
  echo "  git tag v1.0.0          # MAJOR.MINOR.PATCH"
  echo "  git push --tags"
  echo "  ./deploy-dockhub.sh"
  exit 1
fi

REPO="$DOCKERHUB_USERNAME/alumaben"
IMAGE_VERSION="$REPO:$VERSION"
IMAGE_LATEST="$REPO:latest"

# --- Login Docker Hub ---
echo "Connexion à Docker Hub..."
echo "$DOCKERHUB_TOKEN" | docker login -u "$DOCKERHUB_USERNAME" --password-stdin

# --- Build avec les deux tags (immuable + mouvant) ---
echo "Build de l'image $IMAGE_VERSION (alias $IMAGE_LATEST)..."
docker build -t "$IMAGE_VERSION" -t "$IMAGE_LATEST" .

# --- Push des deux tags ---
echo "Push vers Docker Hub..."
docker push "$IMAGE_VERSION"
docker push "$IMAGE_LATEST"

echo ""
echo "Images publiées :"
echo "  $IMAGE_VERSION   (immuable, dispo en permanence sur DockerHub)"
echo "  $IMAGE_LATEST    (alias mouvant, pointe sur $VERSION jusqu'au prochain deploy)"
