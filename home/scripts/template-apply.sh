#!/usr/bin/env -S bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Adapted from noctalia-shell (https://github.com/noctalia-dev/noctalia-shell)
# Original copyright (c) 2025 noctalia-dev. Modifications (c) 2026 mugi.
#
# Version minimale pour MangoWC : seules les intégrations réellement
# déclarées dans home/matugen/config.toml sont conservées.

if [ "$#" -lt 1 ]; then
  echo "Error: No application specified." >&2
  echo "Usage: $0 {gtk|cava|mako|btop|zathura} [dark|light]" >&2
  exit 1
fi

APP_NAME="$1"
MODE="${2:-}"

# --- Queue mode -----------------------------------------------------------
# matugen-generate.sh sets KATUGEN_QUEUE so post_hooks only append to a file;
# the queue is then flushed in parallel once matugen has finished.
if [ -n "${KATUGEN_QUEUE:-}" ] && [ -z "${KATUGEN_QUEUE_FLUSHING:-}" ]; then
  {
    if command -v flock >/dev/null 2>&1; then
      flock 9
    fi
    printf '%s\t%s\n' "$APP_NAME" "$MODE" >>"$KATUGEN_QUEUE"
  } 9>>"${KATUGEN_QUEUE}.lock"
  exit 0
fi

case "$APP_NAME" in
mako)
  if command -v makoctl >/dev/null 2>&1 && makoctl reload; then
    echo "Mako reloaded"
  else
    systemctl --user restart mako.service
  fi
  ;;

cava)
  CONFIG_FILE="$HOME/.config/cava/config"

  if [ -f "$CONFIG_FILE" ]; then
    if grep -q '^\[color\]' "$CONFIG_FILE"; then
      if sed -n '/^\[color\]/,/^\[/p' "$CONFIG_FILE" | grep -qE '^theme\s*=\s*"matugen"'; then
        : # Already correct
      elif sed -n '/^\[color\]/,/^\[/p' "$CONFIG_FILE" | grep -qE '^theme\s*='; then
        sed -i -E '/^\[color\]/,/^\[/{s/^theme\s*=.*/theme = "matugen"/}' "$CONFIG_FILE"
      else
        sed -i '/^\[color\]/a theme = "matugen"' "$CONFIG_FILE"
      fi
    else
      printf '\n[color]\ntheme = "matugen"\n' >>"$CONFIG_FILE"
    fi

    if pgrep -x cava >/dev/null 2>&1 &&
      ! pgrep -ax cava | grep -q -- "-p.*stdin"; then
      pkill -USR1 -x cava >/dev/null 2>&1 || true
    fi
  else
    echo "Error: cava config file not found at $CONFIG_FILE" >&2
    exit 1
  fi
  ;;

btop)
  CONFIG_FILE="$HOME/.config/btop/btop.conf"

  if [ -f "$CONFIG_FILE" ]; then
    if grep -qE '^color_theme\s*=\s*"matugen"' "$CONFIG_FILE"; then
      : # Already correct
    elif grep -qE '^color_theme\s*=' "$CONFIG_FILE"; then
      sed -i -E 's/^color_theme\s*=.*/color_theme = "matugen"/' "$CONFIG_FILE"
    else
      echo 'color_theme = "matugen"' >>"$CONFIG_FILE"
    fi

    if pgrep -x btop >/dev/null; then
      pkill -SIGUSR2 -x btop
    fi
  else
    echo "Warning: btop config file not found at $CONFIG_FILE" >&2
  fi
  ;;

zathura)
  ZATHURA_INSTANCES=$(dbus-send --session \
    --dest=org.freedesktop.DBus \
    --type=method_call \
    --print-reply \
    /org/freedesktop/DBus \
    org.freedesktop.DBus.ListNames |
    grep -o 'org.pwmt.zathura.PID-[0-9]*')

  for id in $ZATHURA_INSTANCES; do
    dbus-send --session \
      --dest="$id" \
      --type=method_call \
      /org/pwmt/zathura \
      org.pwmt.zathura.ExecuteCommand \
      string:"source"
  done
  ;;

gtk)
  # Ensure @import url("matugen.css"); is present in gtk-3.0/gtk.css and
  # gtk-4.0/gtk.css. Handles read-only symlinks (NixOS) by converting them
  # to local files. Also sets gsettings color-scheme + GTK theme.
  GTK_IMPORT='@import url("matugen.css");'
  PRIMARY_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
  CUSTOM_CONFIG_DIR="$HOME/.config/gtk-matugen-apps"
  CONFIG_DIRS=("$PRIMARY_CONFIG_DIR")
  if [[ "$CUSTOM_CONFIG_DIR" != "$PRIMARY_CONFIG_DIR" ]]; then
    CONFIG_DIRS+=("$CUSTOM_CONFIG_DIR")
  fi

  for v in gtk-3.0 gtk-4.0; do
    SOURCE_COLORS="$HOME/.config/$v/matugen.css"
    for base in "${CONFIG_DIRS[@]}"; do
      DIR="$base/$v"
      COLORS="$DIR/matugen.css"
      GTK_CSS="$DIR/gtk.css"

      if [[ "$base" == "$CUSTOM_CONFIG_DIR" ]]; then
        [[ -f "$SOURCE_COLORS" ]] || continue
        mkdir -p "$DIR"
        cp --remove-destination "$SOURCE_COLORS" "$COLORS"
      else
        [[ -f "$COLORS" ]] || continue
        mkdir -p "$DIR"
      fi

      if [[ -L "$GTK_CSS" && ! -w "$GTK_CSS" ]]; then
        target="$(readlink -f "$GTK_CSS" 2>/dev/null || true)"
        if [[ -n "$target" && -f "$target" ]]; then
          cp --remove-destination "$target" "$GTK_CSS"
          chmod +w "$GTK_CSS"
        else
          rm -f "$GTK_CSS"
        fi
      fi

      if ! grep -Fq "$GTK_IMPORT" "$GTK_CSS" 2>/dev/null; then
        [[ -e "$GTK_CSS" ]] || : >"$GTK_CSS"
        printf '\n%s\n' "$GTK_IMPORT" >>"$GTK_CSS"
      fi
    done
  done

  # gsettings → dconf fallback for color-scheme + GTK theme.
  TARGET_THEME="adw-gtk3"
  [ "$MODE" = "dark" ] && TARGET_THEME="adw-gtk3-dark"

  theme_installed() {
    local t="$1" d
    for d in "$HOME/.themes" "$HOME/.local/share/themes" \
      /usr/share/themes /usr/local/share/themes; do
      [ -d "$d/$t" ] && return 0
    done
    local IFS=:
    for d in ${XDG_DATA_DIRS:-}; do
      [ -d "$d/themes/$t" ] && return 0
    done
    return 1
  }

  if [ "$MODE" = "dark" ] || [ "$MODE" = "light" ]; then
    if command -v gsettings >/dev/null 2>&1 &&
      gsettings list-schemas 2>/dev/null | grep -q '^org\.gnome\.desktop\.interface$'; then
      gsettings set org.gnome.desktop.interface color-scheme "prefer-$MODE" || true
      if theme_installed "$TARGET_THEME"; then
        gsettings set org.gnome.desktop.interface gtk-theme "$TARGET_THEME" || true
      fi
    elif command -v dconf >/dev/null 2>&1; then
      dconf write /org/gnome/desktop/interface/color-scheme "'prefer-$MODE'" || true
      if theme_installed "$TARGET_THEME"; then
        dconf write /org/gnome/desktop/interface/gtk-theme "'$TARGET_THEME'" || true
      fi
    fi
  fi
  ;;

*)
  echo "Error: Unknown application '$APP_NAME'." >&2
  exit 1
  ;;
esac
