#!/usr/bin/env bash
# Matugen est piloté par le fond d'écran du moniteur défini dans
# ~/.config/katugen/monitor (DP-2 par défaut).
set -Eeuo pipefail

MONITOR="${1:-}"
WALLPAPER="${2:-}"
MONITOR_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/katugen/monitor"
TARGET_MONITOR="$(cat "$MONITOR_FILE" 2>/dev/null || printf 'DP-2')"

# Waypaper exécute post_command pour chaque sortie lors de --restore.
# Les autres écrans gardent leur fond indépendant sans relancer Matugen.
[[ "$MONITOR" == "$TARGET_MONITOR" ]] || exit 0

if [[ -z "$WALLPAPER" || ! -f "$WALLPAPER" ]]; then
  printf 'Waypaper/Matugen : image absente pour %s : %s\n' \
    "$MONITOR" "$WALLPAPER" >&2
  exit 1
fi

# Lancer Matugen en arrière-plan pour ne pas bloquer Waypaper.
mkdir -p "$HOME/.cache"
nohup "$HOME/.local/bin/matugen-generate.sh" dark "$WALLPAPER" \
    >> "$HOME/.cache/matugen-background.log" 2>&1 </dev/null &
exit 0
