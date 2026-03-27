#!/bin/bash
set -e

REPO_URL="https://github.com/LucasRaoul/ALUMABEN.git"

# Cloner le repo si on est dans un dossier vide
if [ ! -f "docker-compose.yml" ]; then
  git clone "$REPO_URL" .
fi

# Créer le .env depuis l'exemple s'il n'existe pas
if [ ! -f ".env" ]; then
  cp .env.example .env
  echo ".env créé depuis .env.example — remplis les valeurs avant de continuer."
  exit 1
fi

docker compose -f docker-compose.dev.yml up -d

echo "Stack dev démarrée :"
echo "  WordPress  → http://localhost:$(grep PORT .env | cut -d= -f2)"
echo "  phpMyAdmin → http://localhost:$(grep PMA_PORT .env | cut -d= -f2)"
