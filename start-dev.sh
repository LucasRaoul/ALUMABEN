#!/bin/bash
set -euo pipefail

REPO_URL="https://github.com/LucasRaoul/ALUMABEN.git"

# --- Récupération du code si premier démarrage dans un dossier vide ---
if [ ! -f "docker-compose.dev.yml" ]; then
  if [ -z "$(ls -A . 2>/dev/null)" ]; then
    git clone "$REPO_URL" .
  else
    echo "Dossier non vide mais docker-compose.dev.yml absent. Clone manuel requis."
    exit 1
  fi
fi

# --- Mise à jour du code (refuse si modifs non commitées) ---
if [ -d .git ]; then
  if ! git diff --quiet || ! git diff --cached --quiet; then
    echo "Avertissement : changements non commités. Skip du git pull."
  else
    echo "Mise à jour du code (git pull)..."
    git pull --ff-only || echo "git pull non fast-forward — à résoudre manuellement."
  fi
fi

# --- Vérification du .env ---
if [ ! -f ".env" ]; then
  cp .env.example .env
  echo ".env créé depuis .env.example — édite les valeurs avant de relancer."
  exit 1
fi

set -a
source .env
set +a

# --- Sauvegarde DB si la stack tourne déjà ---
if docker compose -f docker-compose.dev.yml ps db 2>/dev/null | grep -qE "(Up|running)"; then
  mkdir -p backups
  BACKUP_FILE="backups/db_$(date +%Y%m%d_%H%M%S).sql"
  echo "Sauvegarde DB → $BACKUP_FILE"
  docker compose -f docker-compose.dev.yml exec -T db \
    mariadb-dump -u"${MYSQL_USER}" -p"${MYSQL_PASSWORD}" "${MYSQL_DATABASE}" \
    | grep -v "enable the sandbox mode" > "$BACKUP_FILE"
  echo "Sauvegarde terminée."
else
  echo "Container DB non actif — pas de sauvegarde."
fi

# --- Démarrage des containers ---
echo "Démarrage de la stack dev..."
docker compose -f docker-compose.dev.yml up -d

# --- Attente que WordPress réponde ---
echo "Attente que WordPress réponde..."
for i in {1..60}; do
  if curl -s -o /dev/null -w "%{http_code}" -H "Host: wp.localhost" "http://localhost:83" | grep -qE "200|301|302"; then
    echo "WordPress UP."
    break
  fi
  sleep 2
done

# --- Initialisation WP + activation thème (one-shot via profile init) ---
echo "Initialisation WordPress + activation thème alumaben..."
docker compose -f docker-compose.dev.yml --profile init run --rm wpcli

echo ""
echo "Stack dev démarrée :"
echo "  WordPress  → http://wp.localhost:83"
echo "  phpMyAdmin → http://pma.localhost:83"
