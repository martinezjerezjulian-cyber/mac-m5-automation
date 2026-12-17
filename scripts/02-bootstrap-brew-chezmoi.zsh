#!/usr/bin/env zsh
set -euo pipefail

if [[ ! -x /opt/homebrew/bin/brew ]]; then
  sudo -v
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

eval "$(/opt/homebrew/bin/brew shellenv)"
brew analytics off

if ! grep -q '/opt/homebrew/bin/brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
fi

brew install git chezmoi
chezmoi init
SCRIPT_DIR="${0:A:h}"
CHEZMOI_SRC="$(chezmoi source-path)"
mkdir -p "$CHEZMOI_SRC"
cp "$SCRIPT_DIR/../config/Brewfile" "$CHEZMOI_SRC/Brewfile"

cat <<'IGNORE' > "$CHEZMOI_SRC/.chezmoiignore"
Brewfile
Brewfile.lock.json
README.md
IGNORE

cat <<'TMPL' > "$CHEZMOI_SRC/run_onchange_after_10-brew-bundle.sh.tmpl"
{{- if eq .chezmoi.os "darwin" -}}
#!/usr/bin/env zsh
# Brewfile sha256: {{ include "Brewfile" | sha256sum }}
set -euo pipefail
eval "$(/opt/homebrew/bin/brew shellenv)"
brew bundle --file="{{ .chezmoi.sourceDir }}/Brewfile" --no-upgrade
{{- end -}}
TMPL

touch "$HOME/.zshrc"
chezmoi add "$HOME/.zprofile" "$HOME/.zshrc"
chezmoi apply --verbose
