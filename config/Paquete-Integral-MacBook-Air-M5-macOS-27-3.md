# Paquete Integral de Configuración y Automatización — MacBook Air M5 (24 GB / 512 GB · macOS 27.3)

Este archivo consolida **todo el material técnico, el `Brewfile` unificado, los scripts ejecutables (`01` a `10`, `99` y `03b`), el mantenimiento semanal con limpieza quirúrgica y el flujo de trabajo para Antigravity (modelo Carbon)**, optimizado para trabajar sin redundancias ni pérdida de calidad.

---

## 1\. Reglas de oro del hardware y la sesión (España · macOS 27.3)

* **Energía y carga:** el MacBook Air M5 comercializado en España incluye cable USB-C a MagSafe 3 de 2 m sin cargador en la caja. Usa fuentes USB-PD compatibles (30 W mínimo en 13", 35 W en 15", o 70 W+ para carga rápida). Prioriza el cable USB-C a MagSafe 3 para dejar libres los puertos Thunderbolt 4\. Evita el cable USB-A del cargador de móvil y nunca uses un inflador eléctrico (como el de Xiaomi) para alimentar el portátil.  
* **Sistema y compatibilidad:** actualiza a **macOS 27.3 Golden Gate** antes de automatizar. Instala software nativo ARM64 (Apple Silicon) ante la restricción progresiva de Rosetta 2 a partir de macOS 28\. En España, Siri AI en español está disponible en Mac desde macOS 27.2, mientras que *iPhone Mirroring* sigue sin estar disponible en la UE por la DMA.  
* **Memoria y almacenamiento (24 GB RAM / 512 GB SSD):** no instales limpiadores artificiales de RAM; confía en la presión de memoria de macOS y usa `Pearcleaner` para desinstalar apps sin dejar residuos. Mantén margen libre en el SSD interno (\~75–125 GB de referencia) y descarga cachés pesadas o bibliotecas grandes a un SSD externo APFS.  
* **Seguridad y secretos:** guarda la clave de recuperación de FileVault fuera del Mac al activarlo (`-outputplist`), protege `sudo` con Touch ID (`/etc/pam.d/sudo_local`), activa el cortafuegos y modo invisible (`socketfilterfw`), desactiva `womp` para ahorrar batería en mochila y mantén claves SSH (`UseKeychain`) y la API Key de Google en el Llavero de macOS / `direnv` (nunca en texto plano en Git).

---

## 2\. `Brewfile` unificado y seguro

```
# ==============================================================================
# Brewfile Unificado y Seguro — MacBook Air M5 (24 GB / 512 GB / macOS 27.3)
# ==============================================================================

tap "domt4/autoupdate"

# --- Base, dotfiles, mantenimiento y salud SSD ---
brew "git"
brew "chezmoi"
brew "smartmontools"      # Telemetría NVMe del SSD
brew "dockutil"           # Gestión del Dock
brew "pam-reattach"       # Touch ID para sudo en tmux
brew "topgrade"           # Actualizador unificado bajo demanda
brew "pinentry-mac"       # Diálogo seguro para sudo en autoupdate

# --- Stack CLI (Python, entornos, sincronización y limpieza) ---
brew "uv"                 # Gestión de Python y entornos virtuales
brew "direnv"             # Variables de entorno automáticas por carpeta
brew "rclone"             # Sincronización en la nube desde terminal
brew "fdupes"             # Detección segura de duplicados

# --- IA local y virtualización eficiente (100 % ARM64) ---
cask "ollama-app"         # Cask oficial (evita el fallo de la fórmula en Apple Silicon)
cask "orbstack"           # Contenedores Docker con RAM dinámica
cask "utm"                # Virtualización ligera para Apple Silicon

# --- Productividad, desarrollo y conocimiento ---
cask "raycast"            # Lanzador, gestión de ventanas, portapapeles y snippets
cask "pearcleaner"        # Desinstalador nativo Swift (sin limpiadores de RAM)
cask "visual-studio-code" # Editor principal (GitHub Copilot)
cask "obsidian"           # Notas y base de conocimiento
cask "zotero"             # Gestión bibliográfica
cask "brave-browser"      # Navegador secundario Chromium con Shields
```

---

## 3\. Preparación de carpetas y arranque desde Windows

### Desde Windows (PowerShell)

```
New-Item -ItemType Directory -Force -Path "$HOME\mac-m5-automation\scripts", "$HOME\mac-m5-automation\config"
```

### En el MacBook Air M5 (Terminal)

```sh
mkdir -p "$HOME/mac-setup" "$HOME/.local/bin" "$HOME/.local/log"
cd "$HOME/mac-setup"
```

---

## 4\. Scripts ejecutables (`01` a `03b`, `07` adaptado y `10` / `99`)

### `01-base-security.zsh`

```sh
#!/usr/bin/env zsh
set -euo pipefail

MAC_COMPUTER_NAME="AirM5-Workstation"
MAC_LOCAL_HOSTNAME="airm5-workstation"

PLACEHOLDER="/tmp/.com.apple.dt.CommandLineTools.installondemand.in-progress"
TMP_PLIST=""
cleanup() {
  rm -f "$PLACEHOLDER"
  [[ -n "$TMP_PLIST" ]] && rm -f "$TMP_PLIST"
}
trap cleanup EXIT

echo "=== [1/6] Información de hardware y compilación macOS ==="
sw_vers
sysctl -n machdep.cpu.brand_string
echo "RAM física (bytes): $(sysctl -n hw.memsize)"

echo "\n=== [2/6] Configurando nombre neutral de equipo ==="
sudo scutil --set ComputerName "$MAC_COMPUTER_NAME"
sudo scutil --set HostName "$MAC_LOCAL_HOSTNAME"
sudo scutil --set LocalHostName "$MAC_LOCAL_HOSTNAME"
dscacheutil -flushcache

echo "\n=== [3/6] Instalando Xcode Command Line Tools ==="
if ! xcode-select -p >/dev/null 2>&1; then
  touch "$PLACEHOLDER"
  CLT_LABEL=$(softwareupdate -l 2>/dev/null \
    | grep -E '\*.*Command Line Tools' \
    | tail -n 1 \
    | sed -E 's/^[^C]*(Command Line Tools.*)/\1/' \
    | tr -d '\n' || true)
  if [[ -n "$CLT_LABEL" ]]; then
    sudo softwareupdate -i "$CLT_LABEL" --verbose
  else
    xcode-select --install || true
  fi
  rm -f "$PLACEHOLDER"
else
  echo "Xcode CLT ya instalado en: $(xcode-select -p)"
fi

echo "\n=== [4/6] Comprobando actualizaciones y catálogo ==="
softwareupdate --list || true

echo "\n=== [5/6] Verificando y activando FileVault ==="
FV_STATUS=$(fdesetup status || true)
echo "$FV_STATUS"
if [[ "$FV_STATUS" == *"FileVault is Off."* ]]; then
  TMP_PLIST="/tmp/filevault-prk-$$.plist"
  umask 077
  sudo fdesetup enable -outputplist > "$TMP_PLIST"
  PRK=$(/usr/libexec/PlistBuddy -c "Print :RecoveryKey" "$TMP_PLIST" 2>/dev/null || true)
  echo "=================================================================="
  echo "CLAVE DE RECUPERACION PERSONAL FILEVAULT:"
  echo "  $PRK"
  echo "=================================================================="
  read -r "_?Pulsa Intro SOLO tras guardarla fuera del Mac para borrar el temporal..."
  rm -f "$TMP_PLIST"
  TMP_PLIST=""
else
  diskutil apfs listcryptoUsers / | grep -E 'Type:|User:' || true
fi

echo "\n=== [6/6] Auditoría preventiva de apps Intel ==="
system_profiler SPApplicationsDataType 2>/dev/null | grep -B 6 -A 2 "Kind: Intel" || true
```

### `02-bootstrap-brew-chezmoi.zsh`

```sh
#!/usr/bin/env zsh
set -euo pipefail

if ! command -v brew >/dev/null 2>&1; then
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

eval "$(/opt/homebrew/bin/brew shellenv)"
brew analytics off

if ! grep -q '/opt/homebrew/bin/brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
fi

brew install git chezmoi
chezmoi init

CHEZMOI_SRC="$(chezmoi source-path)"
mkdir -p "$CHEZMOI_SRC"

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

chmod +x "$CHEZMOI_SRC/run_onchange_after_10-brew-bundle.sh.tmpl"
chezmoi apply --verbose
touch "$HOME/.zshrc"
chezmoi add "$HOME/.zprofile" "$HOME/.zshrc"
```

### `03-macos-defaults.zsh`

```sh
#!/usr/bin/env zsh
set -euo pipefail

eval "$(/opt/homebrew/bin/brew shellenv)"
osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
defaults write com.apple.finder NewWindowTarget -string "PfHm"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/"
defaults write com.apple.finder FXPreferredViewStyle -string "clmv"
defaults write com.apple.finder QLEnableTextSelection -bool true
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock mru-spaces -bool false
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false

defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag -bool true

SCREENSHOT_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$SCREENSHOT_DIR"
defaults write com.apple.screencapture location-screenshot -string "$SCREENSHOT_DIR"
defaults write com.apple.screencapture location -string "$SCREENSHOT_DIR"

sudo pmset -b displaysleep 5
sudo pmset -c displaysleep 15

killall Finder Dock SystemUIServer WindowManager 2>/dev/null || true
```

### `03b-extras-seguros.zsh`

```sh
#!/usr/bin/env zsh
set -euo pipefail

eval "$(/opt/homebrew/bin/brew shellenv)"

echo "=== [1/4] Desactivando despertador por red (womp) ==="
sudo pmset -a womp 0

echo "\n=== [2/4] Configurando direnv y limpieza quirúrgica en ~/.zshrc ==="
touch "$HOME/.zshrc"

if ! grep -q 'eval "$(direnv hook zsh)"' "$HOME/.zshrc"; then
  echo 'eval "$(direnv hook zsh)"' >> "$HOME/.zshrc"
fi

if ! grep -q 'alias limpiar-caches-seguro=' "$HOME/.zshrc"; then
  cat <<'ALIAS' >> "$HOME/.zshrc"

alias limpiar-caches-seguro='brew cleanup -s && (command -v uv >/dev/null && uv cache prune || true) && (command -v pip3 >/dev/null && pip3 cache purge || true)'
ALIAS
fi

echo "\n=== [3/4] Configurando clave SSH ed25519 y Llavero ==="
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

SSH_KEY="$HOME/.ssh/id_ed25519"
if [[ ! -f "$SSH_KEY" ]]; then
  read -r "GIT_EMAIL?Introduce tu email de GitHub para la clave SSH: "
  ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$SSH_KEY"
  eval "$(ssh-agent -s)" >/dev/null
  ssh-add --apple-use-keychain "$SSH_KEY"
fi

SSH_CONFIG="$HOME/.ssh/config"
if ! grep -q "Host github.com" "$SSH_CONFIG" 2>/dev/null; then
  cat <<'SSHCFG' >> "$SSH_CONFIG"

Host github.com
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519
SSHCFG
  chmod 600 "$SSH_CONFIG"
fi

echo "\n=== [4/4] Pauta para API Key de Google en Llavero ==="
echo 'Guarda la clave con: security add-generic-password -a "$USER" -s "GOOGLE_SPACE_API_KEY" -w "TU_CLAVE"'
echo 'En .envrc del proyecto usa: export GOOGLE_SPACE_API_KEY=$(security find-generic-password -a "$USER" -s "GOOGLE_SPACE_API_KEY" -w)'

chezmoi add "$HOME/.zshrc" 2>/dev/null || true
```

### `07-unattended-maintenance.zsh` (con limpieza quirúrgica semanal)

```sh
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
```

---

## 5\. Flujo de trabajo eficiente con Antigravity (modelo Carbon)

1. **Abre solo la carpeta del proyecto como workspace** (`mac-m5-automation`) para que Carbon lea archivos concretos sin necesidad de reenviar todo el historial en cada turno.  
2. **Pide cambios quirúrgicos por archivo** y exige únicamente el bloque modificado o el archivo actualizado con una línea de explicación por cambio, sin repetir prosa larga.  
3. **Divide las revisiones en 2 o 3 bloques cortos** (por ejemplo: `Brewfile` \+ `01` a `04` y `03b`; luego `05` a `08`; al final `09`, `10` y `99`).