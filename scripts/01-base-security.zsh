#!/usr/bin/env zsh
set -euo pipefail

MAC_COMPUTER_NAME="AirM5-Workstation"
MAC_LOCAL_HOSTNAME="airm5-workstation"
PLACEHOLDER="/tmp/.com.apple.dt.CommandLineTools.installondemand.in-progress"
TMP_PLIST=""

cleanup() {
  local rc=$?
  rm -f "$PLACEHOLDER"
  if [[ -n "$TMP_PLIST" ]]; then rm -f "$TMP_PLIST"; fi
  return $rc
}
trap cleanup EXIT

sw_vers
sysctl -n machdep.cpu.brand_string
sudo scutil --set ComputerName "$MAC_COMPUTER_NAME"
sudo scutil --set HostName "$MAC_LOCAL_HOSTNAME"
sudo scutil --set LocalHostName "$MAC_LOCAL_HOSTNAME"
dscacheutil -flushcache

if ! xcode-select -p >/dev/null 2>&1; then
  touch "$PLACEHOLDER"
  CLT_LABEL=$(softwareupdate -l 2>/dev/null | sed -nE 's/^[[:space:]]*\*[[:space:]]*Label:[[:space:]]*(Command Line Tools.*[^[:space:]])[[:space:]]*$/\1/p' | tail -n 1 || true)
  if [[ -n "$CLT_LABEL" ]]; then
    sudo softwareupdate -i "$CLT_LABEL" --verbose
  else
    xcode-select --install || true
    until xcode-select -p >/dev/null 2>&1; do sleep 5; done
  fi
  rm -f "$PLACEHOLDER"
fi

FV_STATUS=$(fdesetup status || true)
echo "$FV_STATUS"
if [[ "$FV_STATUS" == *"FileVault is Off."* ]]; then
  umask 077
  TMP_PLIST="$(mktemp "${TMPDIR:-/tmp}/filevault-prk.XXXXXX")"
  sudo fdesetup enable -user "$USER" -outputplist > "$TMP_PLIST"
  PRK=$(/usr/libexec/PlistBuddy -c "Print :RecoveryKey" "$TMP_PLIST" 2>/dev/null || true)
  [[ -n "$PRK" ]] || { echo "ERROR: fdesetup no devolvió RecoveryKey." >&2; exit 1; }
  echo "CLAVE DE RECUPERACION PERSONAL FILEVAULT: $PRK"
  read -r "_?Pulsa Intro SOLO tras guardarla fuera del Mac..."
  rm -f "$TMP_PLIST"
  TMP_PLIST=""
fi
