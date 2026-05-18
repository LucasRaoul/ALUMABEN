#!/bin/bash
set -euo pipefail

# Ce script tourne SUR la VM de production.
# Il est déclenché à distance par start-prod.sh (wrapper SSH côté dev).
# Il pull l'image DockerHub puis démarre la stack prod (compose).

if [ ! -f ".env" ]; then
  echo "Fichier .env manquant. Crée-le à partir de .env.example."
  exit 1
fi

set -a
source .env
set +a

: "${DOCKER_IMAGE:?DOCKER_IMAGE non défini dans .env}"
: "${DOMAIN:?DOMAIN non défini dans .env}"

echo "=== Déploiement prod du $(date '+%Y-%m-%d %H:%M:%S') ==="
echo ""

COMPOSE="docker compose -f docker-compose.prod.yml"

echo "Pull de l'image propriétaire : $DOCKER_IMAGE"
docker pull "$DOCKER_IMAGE"

echo "Démarrage de la stack production..."
$COMPOSE up -d

# --- Vérification de l'état des conteneurs ---
echo ""
echo "État des conteneurs :"
$COMPOSE ps

EXPECTED_SERVICES=("db" "wordpress" "phpmyadmin" "reverseproxy")
FAILED=0
for svc in "${EXPECTED_SERVICES[@]}"; do
  STATE=$($COMPOSE ps --format '{{.State}}' "$svc" 2>/dev/null || echo "absent")
  if [ "$STATE" = "running" ]; then
    echo "  [OK]  $svc → running"
  else
    echo "  [KO]  $svc → $STATE"
    FAILED=1
  fi
done

if [ "$FAILED" -ne 0 ]; then
  echo ""
  echo "Un ou plusieurs conteneurs ne sont pas en état 'running'. Logs des 50 dernières lignes :"
  $COMPOSE logs --tail=50
  exit 1
fi

# --- Vérification que WordPress répond via le proxy ---
echo ""
echo "Attente de la réponse HTTP via le reverse proxy (Host: wp.${DOMAIN})..."
for i in {1..30}; do
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" -H "Host: wp.${DOMAIN}" "http://localhost/" || echo "000")
  if [ "$STATUS" = "200" ] || [ "$STATUS" = "301" ] || [ "$STATUS" = "302" ]; then
    echo "  [OK]  WordPress répond via le proxy (HTTP $STATUS)"
    break
  fi
  if [ "$i" -eq 30 ]; then
    echo "  [KO]  WordPress ne répond pas après 60s (dernier status: $STATUS)"
    $COMPOSE logs --tail=50 wordpress reverseproxy
    exit 1
  fi
  sleep 2
done

echo ""
echo "Stack prod démarrée :"
echo "  WordPress  → http://wp.${DOMAIN}"
echo "  phpMyAdmin → http://pma.${DOMAIN}"
