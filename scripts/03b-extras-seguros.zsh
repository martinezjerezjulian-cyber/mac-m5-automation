#!/usr/bin/env zsh
set -euo pipefail

eval "$(/opt/homebrew/bin/brew shellenv)"
sudo pmset -a womp 0

touch "$HOME/.zshrc"
if ! grep -Fq 'direnv hook zsh' "$HOME/.zshrc"; then
  echo '(( $+commands[direnv] )) && eval "$(direnv hook zsh)"' >> "$HOME/.zshrc"
fi

if ! grep -q 'alias limpiar-caches-seguro=' "$HOME/.zshrc"; then
  cat <<'ALIAS' >> "$HOME/.zshrc"

alias limpiar-caches-seguro='brew cleanup -s && (command -v uv >/dev/null && uv cache prune || true) && (command -v pip3 >/dev/null && pip3 cache purge || true)'
ALIAS
fi

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
SSH_KEY="$HOME/.ssh/id_ed25519"
if [[ ! -f "$SSH_KEY" ]]; then
  read -r "GIT_EMAIL?Introduce tu email de GitHub para la clave SSH: "
  ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$SSH_KEY"
  /usr/bin/ssh-add --apple-use-keychain "$SSH_KEY"
fi

SSH_CONFIG="$HOME/.ssh/config"
(umask 077 && touch "$SSH_CONFIG")
chmod 600 "$SSH_CONFIG"
if ! grep -Eq '^[[:space:]]*Host[[:space:]]+github\.com([[:space:]]|$)' "$SSH_CONFIG"; then
  cat <<'SSHCFG' >> "$SSH_CONFIG"

Host github.com
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519
SSHCFG
fi

echo 'Guarda/actualiza la clave (prompt oculto): security add-generic-password -U -a "$USER" -s "GOOGLE_SPACE_API_KEY" -w'
echo 'En .envrc del proyecto usa: export GOOGLE_SPACE_API_KEY=$(security find-generic-password -a "$USER" -s "GOOGLE_SPACE_API_KEY" -w)'
if [[ -d "$(chezmoi source-path 2>/dev/null || true)" ]]; then chezmoi add "$HOME/.zshrc"; fi
