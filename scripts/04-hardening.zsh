#!/usr/bin/env zsh
set -euo pipefail
eval "$(/opt/homebrew/bin/brew shellenv)"
TMP_SUDO_LOCAL=""
trap '[[ -n "$TMP_SUDO_LOCAL" ]] && rm -f "$TMP_SUDO_LOCAL"' EXIT
echo "Abre OTRA ventana de Terminal y ejecuta: sudo -s antes de continuar."
read -r "_?Pulsa Intro cuando tengas abierta la sesión root de respaldo..."
PAM_REATTACH="$(brew --prefix)/lib/pam/pam_reattach.so"
TMP_SUDO_LOCAL="/tmp/sudo_local.$$"
{
echo "# sudo_local: Touch ID persistente"
[[ -f "$PAM_REATTACH" ]] && echo "auth optional ${PAM_REATTACH} ignore_ssh"
echo "auth sufficient pam_tid.so"
} > "$TMP_SUDO_LOCAL"
sudo install -m 0444 -o root -g wheel "$TMP_SUDO_LOCAL" /etc/pam.d/sudo_local
rm -f "$TMP_SUDO_LOCAL"
TMP_SUDO_LOCAL=""
sudo -k && sudo -v
FW="/usr/libexec/ApplicationFirewall/socketfilterfw"
sudo "$FW" --setglobalstate on
sudo "$FW" --setstealthmode on
mkdir -p "$HOME/.local/log"
sfltool dumpbtm > "$HOME/.local/log/btm-audit-$(date +%Y%m%d).txt"
