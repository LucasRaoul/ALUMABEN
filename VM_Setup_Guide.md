Guide d'installation de la machine virtuelle Debian
Environnement de production — Accès SSH par clé uniquement et configuration Docker
Projet d'infrastructure WordPress


1. Créer la VM
   Lors du provisionnement de votre machine virtuelle Debian sur le service de l'équipe, configurez-la avec les spécifications minimales suivantes :

Setting	Value
OS: Debian 12 (Bookworm) — latest stable
vCPUs: 2 minimum
RAM: 2 GB minimum
Disk:	20 GB minimum (Docker needs space)
Network:	Port 22 (SSH) exposed

2. Générez votre paire de clés SSH (machine locale)
   Exécutez la commande suivante sur votre machine (et non sur le serveur). Cela créera une paire de clés utilisant l'algorithme moderne Ed25519.
   ssh-keygen -t ed25519 -C "your_email@example.com"

Cela produit deux fichiers :
•	Private key (never share this): ~/.ssh/id_ed25519
•	Public key (goes on the server): ~/.ssh/id_ed25519.pub

3. Copiez votre clé publique sur la machine virtuelle.
   Si la machine virtuelle dispose d'un accès par mot de passe temporaire (configuration initiale uniquement), utilisez :
   ssh-copy-id user@your-vm-ip
   Vous pouvez aussi coller manuellement le contenu de votre fichier .pub sur le serveur, dans le répertoire ~/.ssh/authorized_keys. Ensuite, corrigez les permissions sur la machine virtuelle :
   chmod 700 ~/.ssh
   chmod 600 ~/.ssh/authorized_keys

4. Verrouiller SSH (accès par clé uniquement)
   Modifiez le fichier de configuration du serveur SSH sur la machine virtuelle :
   sudo nano /etc/ssh/sshd_config
   Configurez ou confirmez les lignes suivantes :
   PasswordAuthentication no
   PubkeyAuthentication yes
   PermitRootLogin no
   AuthorizedKeysFile .ssh/authorized_keys
   Redémarrez ensuite le démon SSH pour appliquer les modifications :
   sudo systemctl restart sshd

⚠️  Avant de fermer votre session de terminal actuelle, ouvrez un deuxième terminal et vérifiez que la connexion par clé fonctionne. Fermer trop tôt risque de vous bloquer l'accès.

5.Installer Docker et Docker Compose
   Exécutez chaque commande dans l'ordre sur la machine virtuelle :

Mettez à jour le système et installez les prérequis.
sudo apt update && sudo apt upgrade -y
sudo apt install -y ca-certificates curl gnupg
Ajouter la clé GPG officielle de Docker
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
Ajouter le dépôt Docker
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
Installer les packages Docker
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
Autorisez votre utilisateur à exécuter Docker sans sudo
sudo usermod -aG docker $USER

✅ Déconnectez-vous puis reconnectez-vous après cette étape pour que le changement de groupe prenne effet.

6. Ajout de clés SSH de collègues
   Chaque membre de l'équipe doit générer sa propre paire de clés et vous envoyer son fichier .pub. Ajoutez chaque clé sur une nouvelle ligne dans authorized_keys :
   echo "ssh-ed25519 AAAA...their-key... colleague@laptop" >> ~/.ssh/authorized_keys
   Chaque personne se connecte en utilisant :
   ssh user@your-vm-ip
   (Leur client SSH utilisera automatiquement leur clé privée.)

