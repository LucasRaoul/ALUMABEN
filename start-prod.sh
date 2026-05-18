#!/bin/bash
set -euo pipefail

# Ce script tourne sur la MACHINE LOCALE du dev.
# Il se connecte en SSH à la VM de prod et y déclenche start-prod-vm.sh
# (qui fait docker pull + compose up + vérifs).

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

# --- Log local : ./logs/prod-deploy-<timestamp>.log ---
mkdir -p logs
LOG_FILE="logs/prod-deploy-$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "$LOG_FILE") 2>&1

echo "=== Déploiement prod du $(date '+%Y-%m-%d %H:%M:%S') ==="
echo "Connexion SSH à ${SSH_USER}@${SSH_HOST}:${SSH_PORT}"
echo "Repo distant   : ${REMOTE_REPO_DIR}"
echo "Log local      : ${LOG_FILE}"
echo ""

# Pas de -t : on évite le TTY pour garder un log propre (sans codes ANSI).
# L'output reste streamé en temps réel ligne par ligne.
# set -e côté distant : si une commande échoue, ssh remonte exit code != 0
# et le set -e local fait échouer le script ici aussi.
ssh -p "$SSH_PORT" -i "$SSH_KEY_PATH" "$SSH_USER@$SSH_HOST" "
  set -e
  cd $REMOTE_REPO_DIR
  chmod +x start-prod-vm.sh
  ./start-prod-vm.sh
"

echo ""
echo "Déploiement prod terminé. Log : ${LOG_FILE}"
