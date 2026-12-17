#!/usr/bin/env zsh
set -euo pipefail
EXCLUSIONS=("$HOME/.ollama/models" "$HOME/.cache/huggingface" "$HOME/.orbstack" "$HOME/Library/Caches" "/opt/homebrew/Caches" "$HOME/Downloads")
for p in "${EXCLUSIONS[@]}"; do
[[ -e "$p" ]] && sudo tmutil addexclusion -p "$p" && echo "Excluido: $p"
done
