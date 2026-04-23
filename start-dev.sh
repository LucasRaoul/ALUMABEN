#!/bin/bash
set -e

# --- Récupération du code ---
echo "Mise à jour du code..."
if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Erreur : tu as des changements non commités. Fais un commit ou un stash avant de continuer."
  git status --short
  exit 1
fi
git checkout main
git pull origin main

# --- Chargement des variables ---
if [ ! -f ".env" ]; then
  if [ -f ".env.example" ]; then
    cp .env.example .env
    echo ".env créé depuis .env.example — remplis les valeurs avant de continuer."
    exit 1
  else
    echo "Erreur : .env et .env.example introuvables."
    exit 1
  fi
fi
source .env

# --- Sauvegarde DB ---
if docker compose -f docker-compose.dev.yml ps db 2>/dev/null | grep -qE "(Up|running)"; then
  mkdir -p backups
  BACKUP_FILE="backups/db_$(date +%Y%m%d_%H%M%S).sql"
  echo "Sauvegarde DB → $BACKUP_FILE"
  docker compose -f docker-compose.dev.yml exec -T db \
    mysqldump -u"${MYSQL_USER}" -p"${MYSQL_PASSWORD}" "${MYSQL_DATABASE}" > "$BACKUP_FILE"
  echo "Sauvegarde terminée."
else
  echo "Container DB non actif — pas de sauvegarde."
fi

# --- Démarrage des containers ---
echo "Démarrage de la stack dev..."
docker compose -f docker-compose.dev.yml up -d

echo ""
echo "Stack dev démarrée :"
echo "  WordPress  → http://localhost:$(grep DEV_PORT .env | cut -d= -f2)"
echo "  phpMyAdmin → http://localhost:$(grep PMA_PORT .env | cut -d= -f2)"
