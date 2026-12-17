#!/usr/bin/env zsh
set -euo pipefail

eval "$(/opt/homebrew/bin/brew shellenv)"
brew tap domt4/autoupdate
brew trust --command domt4/autoupdate/autoupdate
brew autoupdate delete 2>/dev/null || true
brew autoupdate start 13:00 --upgrade --cleanup --ac-only --notify-on-error

mkdir -p "$HOME/.config"
CHEZMOI_SRC="$(chezmoi source-path)"
cat <<TOML > "$HOME/.config/topgrade.toml"
[misc]
cleanup = true
no_retry = true
disable = ["system"]

[brew]
autoremove = true
greedy_cask = false

[post_commands]
"Actualizar Brewfile en chezmoi" = "/opt/homebrew/bin/brew bundle dump --force --describe --file=${CHEZMOI_SRC}/Brewfile"
TOML

HEALTH_SCRIPT="$HOME/.local/bin/mac-weekly-health.zsh"
cat <<'SCRIPT' > "$HEALTH_SCRIPT"
#!/usr/bin/env zsh
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

LOG_DIR="$HOME/.local/log"
mkdir -p "$LOG_DIR"
REPORT="$LOG_DIR/weekly-health-$(date +%Y-%m-%d).log"

{
  echo "=== Informe semanal de salud y mantenimiento ($(date)) ==="
  df -h /System/Volumes/Data
  tmutil listlocalsnapshots / || true
  [[ -x "$HOME/.local/bin/ssd-health-log" ]] && "$HOME/.local/bin/ssd-health-log" || true
  /usr/sbin/softwareupdate --list --no-scan || true
  brew autoremove || true
  brew cleanup -s || true
  command -v uv >/dev/null 2>&1 && uv cache prune || true
  command -v pip3 >/dev/null 2>&1 && pip3 cache purge || true
  brew outdated || true
  orb status 2>/dev/null || true
} > "$REPORT" 2>&1

find "$LOG_DIR" -name "weekly-health-*.log" -mtime +30 -delete 2>/dev/null || true
SCRIPT
chmod +x "$HEALTH_SCRIPT"

WEEKLY_PLIST="$HOME/Library/LaunchAgents/local.mac.weekly-health.plist"
cat <<PLIST > "$WEEKLY_PLIST"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>local.mac.weekly-health</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/zsh</string>
    <string>${HEALTH_SCRIPT}</string>
  </array>
  <key>StartCalendarInterval</key>
  <dict>
    <key>Weekday</key>
    <integer>0</integer>
    <key>Hour</key>
    <integer>11</integer>
    <key>Minute</key>
    <integer>0</integer>
  </dict>
  <key>StandardOutPath</key>
  <string>${HOME}/.local/log/weekly-health.stdout.log</string>
  <key>StandardErrorPath</key>
  <string>${HOME}/.local/log/weekly-health.stderr.log</string>
  <key>Nice</key>
  <integer>10</integer>
</dict>
</plist>
PLIST

plutil -lint "$WEEKLY_PLIST"
launchctl bootout "gui/$(id -u)/local.mac.weekly-health" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$WEEKLY_PLIST"
