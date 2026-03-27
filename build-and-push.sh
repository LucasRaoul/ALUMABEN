#!/bin/bash
set -e

if [ -z "$1" ]; then
  echo "Usage: ./build-and-push.sh <dockerhub-username>"
  exit 1
fi

IMAGE="$1/alumaben:latest"

docker build -t "$IMAGE" .
docker push "$IMAGE"

echo "Image pushée : $IMAGE"
echo "Ajoute DOCKER_IMAGE=$IMAGE dans ton .env de production."
