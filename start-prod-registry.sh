#!/bin/bash
set -euo pipefail

# Ce script tourne sur la MACHINE LOCALE du dev.
# Il pousse le déploiement sur la VM sans nécessiter de dépôt Git sur la VM.
# La VM a seulement besoin des fichiers d'orchestration (docker-compose.prod.yml, .env, nginx/).

if [ ! -f ".env" ]; then
  echo "Fichier .env manquant. Crée-le à partir de .env.example."
  exit 1
fi

set -a
source .env
set +a

: "${SSH_HOST:?SSH_HOST non défini dans .env}"
: "${SSH_USER:?SSH_USER non défini dans .env}"
SSH_PORT="${SSH_PORT:-22}"
SSH_KEY_PATH="${SSH_KEY_PATH:-$HOME/.ssh/id_ed25519}"
REMOTE_REPO_DIR="${REMOTE_REPO_DIR:-~/ALUMABEN/ALUMABEN}"

# --- Versioning ---
if ! VERSION=$(git describe --tags --exact-match HEAD 2>/dev/null); then
  VERSION=$(git rev-parse --short HEAD 2>/dev/null || echo "dev")
fi

REGISTRY_IMAGE="reg.example.com/alumaben/alumaben:$VERSION"

mkdir -p logs
LOG_FILE="logs/prod-deploy-$(date +%Y%m%d_%H%M%S).log"

# Tee toute la sortie (stdout + stderr) vers le terminal ET le fichier de log.
exec > >(tee -a "$LOG_FILE") 2>&1

echo "=== Déploiement prod Registry du $(date '+%Y-%m-%d %H:%M:%S') ==="
echo "Image à déployer : $REGISTRY_IMAGE"
echo "Connexion SSH à ${SSH_USER}@${SSH_HOST}:${SSH_PORT}"
echo "Dossier VM       : ${REMOTE_REPO_DIR}"
echo ""

# Execution à distance via SSH et Heredoc (sans Git sur la VM)
ssh -p "$SSH_PORT" -i "$SSH_KEY_PATH" "$SSH_USER@$SSH_HOST" \
  "REGISTRY_PASSWORD='$REGISTRY_PASSWORD' REGISTRY_USERNAME='$REGISTRY_USERNAME' REGISTRY_IMAGE='$REGISTRY_IMAGE' REMOTE_REPO_DIR='$REMOTE_REPO_DIR' bash -s" <<'EOF'
  set -e
  cd "$REMOTE_REPO_DIR"

  echo "--- Connexion au registre Harbor ---"
  echo "$REGISTRY_PASSWORD" | docker login -u "$REGISTRY_USERNAME" reg.example.com --password-stdin

  echo ""
  echo "--- Pull de l'image ---"
  DOCKER_IMAGE="$REGISTRY_IMAGE" docker compose -f docker-compose.prod.yml pull wordpress

  echo ""
  echo "--- Démarrage de la stack ---"
  DOCKER_IMAGE="$REGISTRY_IMAGE" docker compose -f docker-compose.prod.yml up -d

  echo ""
  echo "--- Vérification de l'état des conteneurs ---"
  docker compose -f docker-compose.prod.yml ps

  EXPECTED_SERVICES=("db" "wordpress" "phpmyadmin" "proxy")
  FAILED=0
  for svc in "${EXPECTED_SERVICES[@]}"; do
    STATE=$(docker compose -f docker-compose.prod.yml ps --format '{{.State}}' "$svc" 2>/dev/null || echo "absent")
    if [ "$STATE" = "running" ]; then
      echo "  [OK]  $svc → running"
    else
      echo "  [KO]  $svc → $STATE"
      FAILED=1
    fi
  done

  if [ "$FAILED" -ne 0 ]; then
    echo ""
    echo "Un ou plusieurs conteneurs ne sont pas en état 'running'. Logs :"
    docker compose -f docker-compose.prod.yml logs --tail=50
    exit 1
  fi

  echo ""
  echo "--- Vérification HTTP (WordPress) ---"
  PORT=$(grep -E '^PORT=' .env | cut -d= -f2 || echo 80)
  for i in {1..15}; do
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:$PORT" || echo "000")
    if [ "$STATUS" = "200" ] || [ "$STATUS" = "302" ]; then
      echo "  [OK]  WordPress répond (HTTP $STATUS)"
      break
    fi
    if [ "$i" -eq 15 ]; then
      echo "  [KO]  WordPress ne répond pas après 30s (dernier status: $STATUS)"
      docker compose -f docker-compose.prod.yml logs --tail=50 wordpress proxy
      exit 1
    fi
    sleep 2
  done

  echo ""
  echo "Stack déployée avec succès !"
EOF

echo ""
echo "Déploiement prod terminé. Log : ${LOG_FILE}"
