#!/bin/bash
set -e

REPO_URL="https://github.com/LucasRaoul/ALUMABEN.git"

if [ -d ".git" ]; then
  echo "Projet déjà présent → mise à jour..."
  git pull
else

if [ ! -f ".env" ]; then
  cp .env.example .env
  echo ".env créé depuis .env.example — remplis les valeurs avant de continuer."
  exit 1
fi

docker compose -f docker-compose.dev.yml up -d

echo "Attente de WordPress..."
sleep 20

source .env
docker compose -f docker-compose.dev.yml exec -T db mariadb -u"${MYSQL_USER}" -p"${MYSQL_PASSWORD}" "${MYSQL_DATABASE}" -e "
  UPDATE wp_options SET option_value='alumaben' WHERE option_name='template';
  UPDATE wp_options SET option_value='alumaben' WHERE option_name='stylesheet';
"
echo "Thème alumaben activé."

echo "Stack dev démarrée :"
echo "  WordPress  → http://localhost:$(grep DEV_PORT .env | cut -d= -f2)"
echo "  phpMyAdmin → http://localhost:$(grep PMA_PORT .env | cut -d= -f2)"
