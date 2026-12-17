#!/usr/bin/env zsh
set -uo pipefail
eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true
sw_vers
fdesetup status || true
command -v brew >/dev/null && brew --version | head -n 1 || echo "Sin brew"
command -v chezmoi >/dev/null && chezmoi --version || echo "Sin chezmoi"
df -h /System/Volumes/Data
memory_pressure | tail -n 1
