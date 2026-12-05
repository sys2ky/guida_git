#!/bin/bash

# --- CONFIGURAZIONE UTENTE (Modifica con i tuoi dati) ---
GIT_NAME="Il Tuo Nome"
GIT_EMAIL="tua.email@esempio.com"
USB_KEY_PATH="/media/zorin/STORE_N_GO/id_git"

# Dati per la clonazione (Usa l'indirizzo SSH, es: git@github.com:utente/progetto.git)
REPO_URL="git@github.com:tuo-utente/tuo-repository.git"
DEST_DIR="$HOME/Progetti"
# --------------------------------------------------------

echo "🚀 Avvio configurazione GitHub per Zorin Live..."

# 1. Controlla che la chiave sia presente sulla chiavetta
if [ ! -f "$USB_KEY_PATH" ]; then
    echo "❌ Errore: Chiave non trovata in $USB_KEY_PATH"
    echo "Assicurati che la chiavetta STORE_N_GO sia collegata e aperta nel file manager."
    return 1 2>/dev/null || exit 1
fi

# 2. Controlla se Git è installato, altrimenti lo installa
if ! command -v git &> /dev/null; then
    echo "📦 Git non trovato. Aggiornamento pacchetti e installazione..."
    sudo apt-get update -qq && sudo apt-get install -y git -qq
else
    echo "✅ Git è già installato."
fi

# 3. Crea la cartella .ssh e copia la chiave privata
mkdir -p ~/.ssh
chmod 700 ~/.ssh
cp "$USB_KEY_PATH" ~/.ssh/id_git
chmod 600 ~/.ssh/id_git

# 4. Crea il file config
cat << 'EOF' > ~/.ssh/config
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_git
    IdentitiesOnly yes
EOF
chmod 600 ~/.ssh/config

# 5. Aggiunge GitHub agli host conosciuti
ssh-keyscan -t ed25519,rsa github.com >> ~/.ssh/known_hosts 2>/dev/null

# 6. Imposta nome ed email su Git
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

# 7. Avvia l'agente SSH e carica la chiave
eval "$(ssh-agent -s)" > /dev/null
ssh-add ~/.ssh/id_git

# 8. Testa la connessione con GitHub
echo "🔑 Verifica connessione con GitHub..."
ssh -T git@github.com

# 9. Clona il repository nella cartella di destinazione
if [ -n "$REPO_URL" ]; then
    mkdir -p "$DEST_DIR"
    cd "$DEST_DIR" || return
    
    # Ricava il nome della cartella dall'URL del repo
    REPO_NAME=$(basename "$REPO_URL" .git)
    
    if [ ! -d "$REPO_NAME" ]; then
        echo "📥 Clonazione di $REPO_NAME in $DEST_DIR..."
        git clone "$REPO_URL"
        cd "$REPO_NAME" || return
    else
        echo "ℹ️ La cartella $REPO_NAME esiste già in $DEST_DIR."
        cd "$REPO_NAME" || return
    fi
fi

echo "🎉 Tutto pronto! Sei dentro la cartella del progetto."
