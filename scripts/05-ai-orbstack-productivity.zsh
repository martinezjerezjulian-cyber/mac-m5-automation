#!/usr/bin/env zsh
set -euo pipefail
eval "$(/opt/homebrew/bin/brew shellenv)"
PLIST_DIR="$HOME/Library/LaunchAgents"
OLLAMA_PLIST="$PLIST_DIR/local.ollama.env.plist"
mkdir -p "$PLIST_DIR" "$HOME/.local/bin"
cat <<PLIST > "$OLLAMA_PLIST"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
<key>Label</key>
<string>local.ollama.env</string>
<key>ProgramArguments</key>
<array>
<string>/bin/sh</string>
<string>-c</string>
<string>/bin/launchctl setenv OLLAMA_HOST "127.0.0.1:11434"; /bin/launchctl setenv OLLAMA_FLASH_ATTENTION "1"; /bin/launchctl setenv OLLAMA_KV_CACHE_TYPE "q8_0"; /bin/launchctl setenv OLLAMA_CONTEXT_LENGTH "16384"; /bin/launchctl setenv OLLAMA_KEEP_ALIVE "5m"</string>
</array>
<key>RunAtLoad</key>
<true/>
</dict>
</plist>
PLIST
plutil -lint "$OLLAMA_PLIST"
launchctl bootout "gui/$(id -u)/local.ollama.env" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$OLLAMA_PLIST"
launchctl kickstart -k "gui/$(id -u)/local.ollama.env" || true
if command -v ollama >/dev/null 2>&1; then
ollama pull gemma4:12b-mlx
ollama pull gemma4:26b-nvfp4
ollama pull nomic-embed-text
fi
if command -v orb >/dev/null 2>&1; then
orb config set memory_mib 8192
orb config set cpu 4
orb config set rosetta true
orb config set power.pause_in_sleep true
orb config set app.start_at_login false
fi
