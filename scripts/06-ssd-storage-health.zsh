#!/usr/bin/env zsh
set -euo pipefail
eval "$(/opt/homebrew/bin/brew shellenv)"
mkdir -p "$HOME/.local/bin" "$HOME/.local/log"
cat <<'SCRIPT' > "$HOME/.local/bin/ssd-health-log"
#!/usr/bin/env zsh
set -euo pipefail
LOG_CSV="$HOME/.local/log/ssd-nvme-baseline.csv"
[[ ! -f "$LOG_CSV" ]] && echo "fecha,libre_gb,swap" > "$LOG_CSV"
FREE_GB=$(df -g /System/Volumes/Data | awk 'NR==2 {print $4}')
SWAP_USED=$(sysctl -n vm.swapusage | awk -F'used = ' '{print $2}' | awk '{print $1}')
echo "$(date +%Y-%m-%dT%H:%M:%S),${FREE_GB},${SWAP_USED:-NA}" >> "$LOG_CSV"
memory_pressure | tail -n 1
SCRIPT
chmod +x "$HOME/.local/bin/ssd-health-log"
"$HOME/.local/bin/ssd-health-log"
