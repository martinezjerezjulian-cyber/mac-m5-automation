#!/usr/bin/env zsh
set -uo pipefail
case "${1:-}" in
--touchid) sudo rm -f /etc/pam.d/sudo_local && sudo -k ;;
--firewall) sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode off && sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate off ;;
--ollama-env) launchctl bootout "gui/$(id -u)/local.ollama.env" 2>/dev/null || true; rm -f "$HOME/Library/LaunchAgents/local.ollama.env.plist" ;;
*) echo "Uso: $0 [--touchid | --firewall | --ollama-env]" ;;
esac
