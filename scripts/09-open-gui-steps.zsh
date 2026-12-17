#!/usr/bin/env zsh
set -euo pipefail
open_pane() {
echo "\n>>> Abriendo: $1"
open "$2" 2>/dev/null || open -a "System Settings"
read -r "_?Pulsa Intro tras completar este ajuste..."
}
open_pane "Acceso Total al Disco" "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
open_pane "Gestión de apps" "x-apple.systempreferences:com.apple.preference.security?Privacy_AppBundles"
open_pane "Accesibilidad" "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
open_pane "Batería (80 %)" "x-apple.systempreferences:com.apple.Battery-Settings.extension"
open_pane "Siri AI" "x-apple.systempreferences:com.apple.Siri-Settings.extension"
open_pane "Apariencia" "x-apple.systempreferences:com.apple.Appearance-Settings.extension"
open_pane "Concentración" "x-apple.systempreferences:com.apple.Focus-Settings.extension"
