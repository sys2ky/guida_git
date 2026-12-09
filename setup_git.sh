#!/bin/bash

# --- CONFIGURAZIONE UTENTE ---
GIT_NAME="sys2ky"
GIT_EMAIL="sys2ky@hotmail.com"
USB_KEY_PATH="/media/zorin/STORE_N_GO/id_git"
DEST_DIR="$HOME/Progetti"

# --- INPUT UTENTE (PRIMA di costruire REPO_URL) ---
read -e -p "Inserisci nome Repository (utente/nome): " REPO_NAME
REPO_URL="git@github.com:${REPO_NAME}.git"

# --------------------------------------------------------
echo "🚀 Avvio configurazione GitHub per Zorin Live..."

# 1. Controlla che la chiave sia presente
if [ ! -f "$USB_KEY_PATH" ]; then
    echo "❌ Errore: Chiave non trovata in $USB_KEY_PATH"
    exit 1
fi

# 2. Git installato?
if ! command -v git &> /dev/null; then
    echo "📦 Git non trovato. Installazione..."
    sudo apt-get update -qq && sudo apt-get install -y git -qq
else
    echo "✅ Git è già installato."
fi

# 3. Chiave SSH
mkdir -p ~/.ssh
chmod 700 ~/.ssh
cp "$USB_KEY_PATH" ~/.ssh/id_git
chmod 600 ~/.ssh/id_git

# 4. Config SSH
cat << 'EOF' > ~/.ssh/config
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_git
    IdentitiesOnly yes
EOF
chmod 600 ~/.ssh/config

# 5. known_hosts
ssh-keyscan -t ed25519,rsa github.com >> ~/.ssh/known_hosts 2>/dev/null

# 6. Git identity
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

# 7. ssh-agent
eval "$(ssh-agent -s)" > /dev/null
ssh-add ~/.ssh/id_git

# 8. Test connessione
echo "🔑 Verifica connessione con GitHub..."
ssh -T git@github.com

# 9. Clone
mkdir -p "$DEST_DIR"
cd "$DEST_DIR" || exit 1

FOLDER_NAME=$(basename "$REPO_URL" .git)

if [ ! -d "$FOLDER_NAME" ]; then
    echo "📥 Clonazione di $FOLDER_NAME in $DEST_DIR..."
    git clone "$REPO_URL"
    cd "$FOLDER_NAME" || exit 1
else
    echo "ℹ️ La cartella $FOLDER_NAME esiste già."
    cd "$FOLDER_NAME" || exit 1
fi
echo "🎉 Tutto pronto! Sei dentro la cartella del progetto."   
exec bash



