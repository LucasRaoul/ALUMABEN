#!/bin/bash
set -euo pipefail

# Ce script tourne sur la MACHINE LOCALE du dev.
# Il se connecte en SSH à la VM de production, met à jour le repo,
# puis exécute start-prod-vm.sh qui pull l'image DockerHub et démarre la stack.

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

echo "Connexion SSH à ${SSH_USER}@${SSH_HOST}:${SSH_PORT}"
echo "Repo distant   : ${REMOTE_REPO_DIR}"
echo ""

# -t : alloue un TTY → output streamé en temps réel (couleurs, progression docker)
# set -e côté distant : si une commande échoue, ssh remonte un exit code != 0,
# ce qui combiné avec le set -e local fait échouer le script ici aussi.
ssh -t -p "$SSH_PORT" -i "$SSH_KEY_PATH" "$SSH_USER@$SSH_HOST" "
  set -e
  cd $REMOTE_REPO_DIR
  echo '--- Mise à jour du code (git pull) ---'
  git pull --ff-only
  echo ''
  echo '--- Lancement de start-prod-vm.sh ---'
  chmod +x start-prod-vm.sh
  ./start-prod-vm.sh
"

echo ""
echo "Déploiement prod terminé."
